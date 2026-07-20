{{ config(materialized='table') }}

WITH monthly_category_revenue AS (

    SELECT

        YEAR(order_date) AS order_year,

        MONTH(order_date) AS order_month,

        category,

        SUM(net_amount) AS category_revenue

    FROM {{ ref('fact_orders') }}

    WHERE UPPER(payment_status) = 'SUCCESS'

    GROUP BY
        YEAR(order_date),
        MONTH(order_date),
        category

),

top_category_cte AS (

    SELECT DISTINCT

        order_year,

        order_month,

        FIRST_VALUE(category) OVER (

            PARTITION BY order_year,
                         order_month

            ORDER BY category_revenue DESC

        ) AS top_category

    FROM monthly_category_revenue

),

monthly_metrics AS (

    SELECT

        YEAR(order_date) AS order_year,

        MONTH(order_date) AS order_month,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(qty) AS total_quantity,

        SUM(gross_amount) AS total_gross_revenue,

        SUM(net_amount) AS total_net_revenue,

        SUM(gross_amount - net_amount)
            AS total_discount_amount,

        AVG(net_amount)
            AS avg_order_value

    FROM {{ ref('fact_orders') }}

    WHERE UPPER(payment_status) = 'SUCCESS'

    GROUP BY
        YEAR(order_date),
        MONTH(order_date)

)

SELECT

    m.order_year,
    m.order_month,

    m.total_orders,
    m.total_quantity,

    m.total_gross_revenue,
    m.total_net_revenue,

    m.total_discount_amount,

    m.avg_order_value,

    t.top_category

FROM monthly_metrics m

LEFT JOIN top_category_cte t
    ON m.order_year = t.order_year
   AND m.order_month = t.order_month