{# Lowercase, strip common punctuation, drop trailing legal suffixes so names compare cleanly.
   Uses replace() chains (not a global regex) so it behaves the same on Databricks, Snowflake and DuckDB. #}
{% macro normalize_name(col) %}
    trim(
        regexp_replace(
            replace(replace(replace(replace(lower({{ col }}), ',', ''), '.', ''), '''', ''), '&', 'and'),
            ' (llc|inc)$', ''
        )
    )
{% endmacro %}

{# 'billing@Example.com' -> 'example.com' #}
{% macro email_domain(col) %}
    lower(trim(split_part({{ col }}, '@', 2)))
{% endmacro %}
