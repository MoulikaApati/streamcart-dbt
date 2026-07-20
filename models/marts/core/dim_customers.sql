{{
config(
    schema='STREAMCART_SCHEMA'
)
}}

SELECT

    c.customer_id,
    c.customer_name,

    c.email,

    c.phone,

    c.customer_tier,

    c.city,

    c.country_code,

    cfg.country_name,
    cfg.region,
    cfg.currency_default,

    c.total_orders,

    c.total_gross_revenue,

    c.total_net_revenue,

    {{ dbt_utils.safe_divide(
        "total_net_revenue",
        "total_orders"
    ) }} AS avg_order_value,

    c.days_since_last_order,

    c.customer_segment

FROM {{ ref('int_customer_summary') }} c
LEFT JOIN {{ ref('country_config') }} cfg
    ON c.country_code = cfg.country_code