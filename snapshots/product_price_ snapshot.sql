{% snapshot product_price_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='product_id',
        strategy='check',
        check_cols=['list_price', 'is_available']
    )
}}

WITH latest_product AS (

    SELECT

        DATA:product_id::STRING AS product_id,

        DATA:pricing:list_price::FLOAT AS list_price,

        UPPER(DATA:is_available::STRING) AS is_available,

        _LOADED_AT,

        ROW_NUMBER() OVER (
            PARTITION BY DATA:product_id::STRING
            ORDER BY _LOADED_AT DESC
        ) AS rn

    FROM {{ source('raw_streamcart', 'raw_products') }}

)

SELECT

    product_id,
    list_price,
    is_available

FROM latest_product

WHERE rn = 1

{% endsnapshot %}