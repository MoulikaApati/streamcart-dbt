SELECT

    {{ dbt_utils.generate_surrogate_key(
        ['order_id','product_id']
    ) }} AS order_line_key,

    {{ dbt_utils.star(
        from=ref('stg_orders'),
        except=['_loaded_at']
    ) }}

FROM {{ ref('stg_orders') }}