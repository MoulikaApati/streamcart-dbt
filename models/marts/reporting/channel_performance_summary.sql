{{
    config(schema = 'STREAMCART_SCHEMA')
}}
 
WITH channel_metrics AS (
 
    SELECT
 
        order_date,
 
        channel,
 
        COUNT(DISTINCT order_id) AS total_orders,
 
        COUNT(DISTINCT CASE
            WHEN UPPER(payment_status) = 'SUCCESS'
            THEN order_id
        END) AS successful_orders,
 
        SUM(gross_amount) AS total_gross_revenue,
 
        SUM(net_amount) AS total_net_revenue,
 
        AVG(net_amount) AS avg_order_value
 
    FROM {{ ref('fact_orders') }}
 
    GROUP BY
        order_date,
        channel
 
),
 
payment_method_rank AS (
 
    SELECT
 
        order_date,
 
        channel,
 
        payment_method,
 
        COUNT(*) AS payment_count,
 
        RANK() OVER (
 
            PARTITION BY order_date, channel
 
            ORDER BY COUNT(*) DESC
 
        ) AS payment_rank
 
    FROM {{ ref('fact_orders') }}
 
    GROUP BY
        order_date,
        channel,
        payment_method
 
)
 
SELECT
 
    cm.order_date,
 
    cm.channel,
 
    cm.total_orders,
 
    cm.successful_orders,
 
    ROUND(
        cm.successful_orders * 100.0
        / NULLIF(cm.total_orders, 0),
        2
    ) AS success_rate_pct,
 
    cm.total_gross_revenue,
 
    cm.total_net_revenue,
 
    cm.avg_order_value,
 
    pm.payment_method AS most_used_payment_method
 
FROM channel_metrics cm
 
LEFT JOIN payment_method_rank pm
    ON cm.order_date = pm.order_date
   AND cm.channel = pm.channel
   AND pm.payment_rank = 1
 