-- Tese da 8ª rodada: o líder após a rodada 8 termina campeão?
-- Equivale a tese_r8_guardiola.csv, sem os intervalos de confiança
-- (estatística inferencial continua em src/statistics.py).
with desempenho as (
    select * from {{ ref('int_desempenho_por_time') }}
),

tabela_r8 as (
    select
        temporada,
        time,
        sum(pontos)   as pts_r8,
        sum(saldo)    as saldo_r8,
        sum(gols_pro) as gols_r8
    from desempenho
    where rodada <= {{ var('rodada_tese') }}
    group by 1, 2
),

lideres as (
    select *
    from tabela_r8
    qualify row_number() over (
        partition by temporada
        order by pts_r8 desc, saldo_r8 desc, gols_r8 desc, time
    ) = 1
),

classificacao as (
    select * from {{ ref('fct_classificacao_final') }}
),

campeoes as (
    select temporada, time as campeao
    from classificacao
    where rank_performance = 1
),

temporadas as (
    select * from {{ ref('dim_temporadas') }}
),

juntado as (
    select
        l.temporada,
        l.time                                             as lider_r8,
        l.pts_r8,
        l.pts_r8 / ({{ var('rodada_tese') }} * 3) * 100    as aproveitamento_r8,
        t.temporada_completa = 1 and c.time is not null    as valido,
        ch.campeao,
        c.rank_performance                                 as pos_final,
        t.periodo,
        t.temporada_completa
    from lideres as l
    inner join temporadas as t using (temporada)
    left join classificacao as c
        on c.temporada = l.temporada and c.time = l.time
    left join campeoes as ch
        on ch.temporada = l.temporada
)

select
    temporada,
    lider_r8,
    pts_r8,
    aproveitamento_r8,
    if(valido, campeao, null)                       as campeao,
    if(valido, pos_final, null)                     as pos_final_lider_r8,
    if(valido, cast(pos_final = 1 as int64), null)  as tese_confirmada,
    periodo,
    temporada_completa,
    cast(valido as int64)                           as incluida_inferencia
from juntado
