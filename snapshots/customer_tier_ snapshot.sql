{% snapshot customer_tier_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='_loaded_at'
    )
}}

WITH latest_customer AS (

    SELECT

        TRIM(DATA:customer:id::STRING) AS customer_id,

        UPPER(DATA:customer:name::STRING) AS customer_name,

        UPPER(DATA:customer:tier::STRING) AS customer_tier,

        INITCAP(DATA:customer:address:city::STRING) AS city,

        _LOADED_AT,

        ROW_NUMBER() OVER
        (
            PARTITION BY TRIM(DATA:customer:id::STRING)
            ORDER BY _LOADED_AT DESC
        ) AS rn

    FROM {{ source('raw_streamcart','raw_orders') }}

)

SELECT

    customer_id,
    customer_name,
    customer_tier,
    city,
    _LOADED_AT

FROM latest_customer

WHERE rn = 1
{% endsnapshot %}