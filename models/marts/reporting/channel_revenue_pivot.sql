{{
    config(schema='STREAMCART_SCHEMA')
}}
SELECT

order_date,

{{
    dbt_utils.pivot(
        column='channel',
        values=['web','mobile_app','partner_api'],
        agg='sum',
        then_value='net_amount'
    )
}}
from {{ref('fact_orders')}}
group by order_date