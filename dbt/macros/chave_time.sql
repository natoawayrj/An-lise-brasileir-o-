{#- Mesma regra de src/normalize.py::normalized_key:
    remove acentos, minúsculas, & -> " e ", troca não alfanuméricos por espaço. -#}
{% macro chave_time(coluna) -%}
trim(regexp_replace(
    replace(lower(regexp_replace(normalize(trim({{ coluna }}), NFD), r'\p{M}', '')), '&', ' e '),
    r'[^a-z0-9]+', ' '
))
{%- endmacro %}
