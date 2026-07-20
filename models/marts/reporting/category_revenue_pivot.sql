{{
    config(schema = 'STREAMCART_SCHEMA')
}}
 
{% set categories = [
    'ELECTRONICS',
    'APPAREL',
    'HOME GOODS'
] %}
 
WITH order_products AS (
 
    SELECT
 
        o.customer_id,
        p.category,
        o.net_amount
 
    FROM {{ ref('stg_orders') }} o
 
    LEFT JOIN {{ ref('stg_products') }} p
        ON o.product_id = p.product_id
 
)
 
SELECT
 
    customer_id,
 
    {% for cat in categories %}
 
    SUM(
        CASE
            WHEN category = '{{ cat }}'
            THEN net_amount
            ELSE 0
        END
    ) AS {{ cat | lower | replace(' ','_') }}_revenue
 
    {% if not loop.last %},{% endif %}
 
    {% endfor %}
 
FROM order_products
 
GROUP BY customer_id