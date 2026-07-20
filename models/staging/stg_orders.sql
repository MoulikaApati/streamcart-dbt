{{
    config(
        schema='STREAMCART_SCHEMA',
        materialized='incremental',
        unique_key='order_line_key',
        incremental_strategy='merge',
        on_schema_change='append_new_columns',
        cluster_by=['order_date'],
 
       
    )
}}

WITH source_data AS (

    SELECT
        DATA,
        _LOADED_AT,
        _SOURCE

    FROM {{ source('raw_streamcart', 'raw_orders') }}

    {% if var('lookback_days', none) %}

    WHERE _LOADED_AT >= DATEADD(
        day,
        -{{ var('lookback_days') }},
        CURRENT_TIMESTAMP()
    )

    {% endif %}

),

flattened AS (

    SELECT

        DATA:event_id::STRING AS event_id,

        UPPER(
            DATA:event_type::STRING
        ) AS event_type,

        TO_TIMESTAMP(
            DATA:occurred_at::STRING,
            'DD/MM/YYYY HH24:MI:SS'
        ) AS occurred_at,

        TRIM(
            DATA:customer:id::STRING
        ) AS customer_id,

        {% if target.name == 'prod' %}

            UPPER(DATA:customer:name::STRING)
                AS customer_name,

            LOWER(DATA:customer:email::STRING)
                AS email,

        {% else %}

            'Customer_' ||
            TRIM(DATA:customer:id::STRING)
                AS customer_name,

            MD5(
                LOWER(DATA:customer:email::STRING)
            ) AS email,

        {% endif %}

        REGEXP_REPLACE(
            DATA:customer:phone::STRING,
            '[^0-9]',
            ''
        ) AS phone,

        UPPER(
            DATA:customer:tier::STRING
        ) AS customer_tier,

        INITCAP(
            DATA:customer:address:city::STRING
        ) AS city,

        DATA:customer:address:state::STRING AS state,

        DATA:customer:address:country::STRING AS country,

        DATA:order:order_id::STRING AS order_id,

        LOWER(
            DATA:order:channel::STRING
        ) AS channel,

        UPPER(
            DATA:order:currency::STRING
        ) AS currency,

        {{ clean_amount(
            "DATA:order:total_amount::STRING"
        ) }} AS total_amount,

        DATA:order:payment:method::STRING AS payment_method,

        UPPER(
            DATA:order:payment:status::STRING
        ) AS payment_status,

        DATA:order:payment:gateway::STRING AS gateway,

        {{ parse_date_flexible(
            "DATA:order:placed_at::STRING",
            "DD/MM/YYYY",
            "YYYY-MM-DD"
        ) }} AS order_date,

        DATA:metadata:app_version::STRING AS app_version,

        DATA:metadata:is_test_event::STRING AS is_test_event,

        _LOADED_AT,

        item.value:product_id::STRING AS product_id,

        TRY_TO_NUMBER(
            item.value:qty::STRING
        ) AS qty,

        {{ clean_amount(
            "item.value:unit_price::STRING"
        ) }} AS unit_price,

        item.value:discount_pct::NUMBER AS discount_pct

    FROM source_data,
         LATERAL FLATTEN(
             INPUT => DATA:order:items
         ) item

),

cleaned AS (

    SELECT *

    FROM flattened

    WHERE LOWER(is_test_event) <> 'true'

),

deduped AS (

    SELECT *

    FROM cleaned

    QUALIFY ROW_NUMBER() OVER (

        PARTITION BY event_id,
                     product_id

        ORDER BY _LOADED_AT DESC

    ) = 1

)

SELECT

    event_id,
    event_type,
    occurred_at,

    customer_id,
    customer_name,
    email,
    phone,
    customer_tier,

    city,
    state,
    country,

    order_id,
    order_date,

    channel,
    currency,

    payment_method,
    payment_status,
    gateway,

    product_id,

    COALESCE(qty,1) AS qty,

    unit_price,

    CASE
        WHEN discount_pct >
             {{ var('discount_threshold',60) }}
        THEN NULL
        ELSE discount_pct
    END AS discount_pct,

    unit_price * COALESCE(qty,1)
        AS gross_amount,

    {{ safe_net_amount(
        "unit_price * COALESCE(qty,1)",
        "CASE
            WHEN discount_pct > "
            ~ var('discount_threshold',60)
            ~ "
            THEN NULL
            ELSE discount_pct
           END" 
    ) }} AS net_amount,

    app_version,
    _LOADED_AT

FROM deduped