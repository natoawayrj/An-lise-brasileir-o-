-- Uma linha por temporada, com o resumo que define se ela é completa (380 jogos, 20 clubes, 38 rodadas).
with desempenho as (
    select * from {{ ref('int_desempenho_por_time') }}
),

resumo as (
    select
        temporada,
        count(*)                                              as linhas,
        count(distinct partida_id)                            as partidas_agendadas,
        count(distinct if(partida_realizada, partida_id, null)) as partidas_jogadas,
        count(distinct time)                                  as clubes,
        count(distinct rodada)                                as rodadas
    from desempenho
    group by 1
)

select
    *,
    cast(
        partidas_agendadas = {{ var('partidas_por_temporada') }}
        and partidas_jogadas = {{ var('partidas_por_temporada') }}
        and clubes = {{ var('clubes_por_temporada') }}
        and rodadas = {{ var('rodadas_por_temporada') }}
    as int64)                                                  as temporada_completa,
    if(temporada <= 2017, 'Pre-ruptura (2007-2017)', 'Pos-ruptura (2018-2025)') as periodo
from resumo
