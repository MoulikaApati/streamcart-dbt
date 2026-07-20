{{
    config(
        schema='STREAMCART_SCHEMA',
        materialized='incremental',
        unique_key='order_line_key',
        incremental_strategy='merge',
        on_schema_change='sync_all_columns',
        cluster_by=['order_date'],

        post_hook=[

            "ALTER TABLE {{ this }} CLUSTER BY (order_date)",

            "{% if target.name == 'prod' %}GRANT SELECT ON {{ this }} TO ROLE prod_reader{% endif %}"

        ]
    )
}}

SELECT

    {{ dbt_utils.generate_surrogate_key(
        ['order_id','product_id']
    ) }} AS order_line_key,

    o.event_id,
    o.order_id,
    o.order_date,
    o.occurred_at,

    o.customer_id,
    o.customer_name,
    o.customer_tier,

    o.product_id,
    o.product_name,
    o.category,
    o.sub_category,
    o.brand,

    o.channel,

    cm.channel_label,
    cm.channel_group,

    o.currency,

    o.payment_method,
    o.payment_status,
    o.gateway,

    o.qty,
    o.unit_price,
    o.discount_pct,

    o.gross_amount,
    o.net_amount,

    o.margin_pct,

    o.is_discounted,
    o.is_low_stock

    {% if var('show_margin', false) %}

    ,

    ROUND(
        (
            net_amount -
            (unit_price * qty)
        )
        /
        NULLIF(net_amount,0)
        *100,
        2
    ) AS effective_margin_pct

    {% endif %}

FROM {{ ref('int_orders_enriched') }} o

LEFT JOIN {{ ref('channel_mapping') }} cm
    ON o.channel = cm.channel_code

{% if is_incremental() %}

WHERE order_date >
(
    SELECT MAX(order_date)
    FROM {{ this }}
)

{% endif %}