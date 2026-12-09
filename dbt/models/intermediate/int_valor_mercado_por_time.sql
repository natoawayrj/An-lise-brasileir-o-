-- Valor de mercado médio por clube e temporada (média dos jogos + valor manual de 2025).
with valores as (
    select temporada, time_fonte, valor_mercado from {{ ref('stg_brasileirao__valor_mercado_jogos') }}
    union all
    select temporada, time_fonte, valor_mercado from {{ ref('stg_brasileirao__valor_mercado_2025') }}
),

de_para as (
    select * from {{ ref('de_para_times') }}
)

select
    v.temporada,
    coalesce(dp.time_canonico, v.time_fonte) as time,
    avg(v.valor_mercado)                     as valor_mercado
from valores as v
left join de_para as dp on dp.chave_time = {{ chave_time('v.time_fonte') }}
where v.valor_mercado is not null
group by 1, 2
