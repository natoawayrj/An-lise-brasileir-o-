-- Desempenho final x valor de mercado. Equivale a investimento_vs_desempenho.csv.
with classificacao as (
    select * from {{ ref('fct_classificacao_final') }}
),

valores as (
    select * from {{ ref('int_valor_mercado_por_time') }}
),

temporadas as (
    select temporada, temporada_completa from {{ ref('dim_temporadas') }}
),

cruzado as (
    select
        c.temporada,
        c.time,
        c.pontos,
        c.saldo,
        c.vitoria,
        v.valor_mercado,
        c.rank_performance,
        row_number() over (
            partition by c.temporada
            order by v.valor_mercado desc, c.time
        ) as rank_financeiro,
        t.temporada_completa
    from classificacao as c
    inner join valores as v using (temporada, time)
    left join temporadas as t using (temporada)
)

select
    temporada,
    time,
    pontos,
    saldo,
    vitoria,
    valor_mercado,
    rank_performance,
    rank_financeiro,
    cast(rank_performance <= 4 as int64) as no_g4_real,
    cast(rank_financeiro <= 4 as int64)  as no_g4_financeiro,
    if(temporada >= 2018 and time in ('Flamengo', 'Palmeiras'), 'Duo Dominante (Fla/Pal)', 'Outros') as destaque_gestao,
    temporada_completa
from cruzado
