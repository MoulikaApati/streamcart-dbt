{{  config(schema = 'STREAMCART_SCHEMA') }}

WITH product_sales AS (

    SELECT

        product_id,

        product_name,

        category,

        COUNT(DISTINCT order_id)
            AS total_orders,

        SUM(qty)
            AS total_quantity_sold,

        SUM(gross_amount)
            AS total_gross_revenue,

        SUM(net_amount)
            AS total_net_revenue

    FROM {{ ref('fact_orders') }}

    GROUP BY

        product_id,
        product_name,
        category

),

product_inventory AS (

    SELECT

        product_id,

        qty_on_hand,

        reorder_level

    FROM {{ ref('stg_products') }}

)

SELECT

    ps.product_id,

    ps.product_name,

    ps.category,

    ps.total_orders,

    ps.total_quantity_sold,

    ps.total_gross_revenue,

    ps.total_net_revenue,

    pi.qty_on_hand,

    pi.reorder_level,

    RANK() OVER (

        PARTITION BY ps.category

        ORDER BY ps.total_net_revenue DESC

    ) AS revenue_rank

FROM product_sales ps

LEFT JOIN product_inventory pi

    ON ps.product_id = pi.product_id