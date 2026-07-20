WITH source_data AS (

    SELECT
        DATA,
        _LOADED_AT
    FROM {{ source('raw_streamcart', 'raw_products') }}

),

extracted AS (

    SELECT

        DATA:product_id::STRING AS product_id,

        TRIM(
            DATA:name::STRING
        ) AS product_name,

        UPPER(
            DATA:category::STRING
        ) AS category,

        LOWER(
            DATA:sub_category::STRING
        ) AS sub_category,

        INITCAP(
            DATA:brand::STRING
        ) AS brand,

        DATA:pricing:cost_price::NUMBER(18,2) AS cost_price,

        DATA:pricing:list_price::NUMBER(18,2) AS list_price,

        UPPER(
            DATA:pricing:currency::STRING
        ) AS currency,

        TRY_TO_NUMBER(
            DATA:stock:qty_on_hand::STRING
        ) AS qty_on_hand,

        TRY_TO_NUMBER(
            DATA:stock:reorder_lvl::STRING
        ) AS reorder_level,

        DATA:stock:warehouse::STRING AS warehouse,

        DATA:is_available::STRING AS is_available_raw,

        DATA:specs:weight_kg::FLOAT AS weight_kg,

        DATA:specs:warranty_yr::INTEGER AS warranty_yr,

        DATA:tags AS tags,

        _LOADED_AT

    FROM source_data

),

cleaned AS (

    SELECT

        *,

        CASE
            WHEN UPPER(is_available_raw) IN ('YES','TRUE','1')
                THEN TRUE
            WHEN UPPER(is_available_raw) IN ('NO','FALSE','0')
                THEN FALSE
            ELSE NULL
        END AS is_available

    FROM extracted

),

deduped AS (

    SELECT *

    FROM cleaned

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY product_id
        ORDER BY _LOADED_AT DESC
    ) = 1

)

SELECT

    product_id,
    product_name,
    category,
    sub_category,
    brand,

    cost_price,
    list_price,
    currency,

    qty_on_hand,
    reorder_level,
    warehouse,

    is_available,

    weight_kg,
    warranty_yr,

    tags,

    ROUND(
        (
            (list_price - cost_price)
            / NULLIF(cost_price,0)
        ) * 100,
        2
    ) AS margin_pct,

    CASE
        WHEN qty_on_hand < reorder_level
            THEN TRUE
        ELSE FALSE
    END AS is_low_stock,

    _LOADED_AT

FROM deduped