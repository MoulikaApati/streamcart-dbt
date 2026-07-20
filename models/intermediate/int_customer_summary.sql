{{ config(materialized='ephemeral') }}

WITH success_orders AS (

    SELECT *

    FROM {{ ref('int_orders_enriched') }}

    WHERE UPPER(payment_status) = 'SUCCESS'

)

SELECT

    customer_id,

    MAX(customer_name)
        AS customer_name,

    MAX(email)
        AS email,

    MAX(phone)
        AS phone,

    MAX(customer_tier)
        AS customer_tier,

    MAX(city)
        AS city,

    MAX(country)
        AS country_code,

    COUNT(DISTINCT order_id)
        AS total_orders,

    SUM(gross_amount)
        AS total_gross_revenue,

    SUM(net_amount)
        AS total_net_revenue,

    AVG(net_amount)
        AS avg_order_value,

    DATEDIFF(
        'day',
        MAX(order_date),
        CURRENT_DATE
    ) AS days_since_last_order,

    CASE

        WHEN COUNT(DISTINCT order_id) >= 10
            THEN 'Platinum'

        WHEN COUNT(DISTINCT order_id) >= 5
            THEN 'Gold'

        WHEN COUNT(DISTINCT order_id) >= 2
            THEN 'Silver'

        ELSE 'Bronze'

    END AS customer_segment

FROM success_orders

GROUP BY customer_id