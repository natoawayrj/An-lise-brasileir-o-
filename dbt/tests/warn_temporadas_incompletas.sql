-- Aviso (não bloqueia): temporadas fora do contrato de 380 jogos / 20 clubes / 38 rodadas.
-- Esperado hoje: 2024, que tem jogos faltando na fonte.
{{ config(severity = 'warn') }}

select *
from {{ ref('dim_temporadas') }}
where temporada_completa = 0
