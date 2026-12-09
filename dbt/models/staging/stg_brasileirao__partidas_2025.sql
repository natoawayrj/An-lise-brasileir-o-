-- Partidas da temporada_fim, vindas de campeonato-brasileiro-full.csv (datas em dd/mm/aaaa).
with fonte as (
    select * from {{ source('brasileirao_raw', 'brasileirao_full') }}
),

tipado as (
    select
        concat('{{ var("temporada_fim") }}-', id)                  as partida_id_fonte,
        safe.parse_date('%d/%m/%Y', data)                          as data_partida,
        safe_cast(rodata as int64)                                 as rodada,
        trim(mandante)                                             as mandante,
        trim(visitante)                                            as visitante,
        safe_cast(mandante_placar as int64)                        as gols_mandante,
        safe_cast(visitante_placar as int64)                       as gols_visitante,
        trim(arena)                                                as estadio,
        'campeonato-brasileiro-full.csv'                           as fonte
    from fonte
)

select
    {{ var('temporada_fim') }} as temporada,
    *
from tipado
where extract(year from data_partida) = {{ var('temporada_fim') }}
