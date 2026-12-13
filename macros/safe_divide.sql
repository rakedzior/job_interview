-- Arguments are reviewed SQL expressions from project code, not user input.
{% macro safe_divide(numerator_sql, denominator_sql) -%}
    ({{ numerator_sql }} / nullif({{ denominator_sql }}, 0))
{%- endmacro %}
