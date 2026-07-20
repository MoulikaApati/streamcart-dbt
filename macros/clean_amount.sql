{% macro clean_amount(col) %}

CAST(
    TRIM(
        REGEXP_REPLACE(
            {{ col }},
            '[$,]',
            ''
        )
    ) AS NUMBER(12,2)
)

{% endmacro %}