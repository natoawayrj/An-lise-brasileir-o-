-- Partidas de 2007 até a temporada anterior a temporada_fim, vindas de Campeonato.csv.
with fonte as (
    select * from {{ source('brasileirao_raw', 'campeonato') }}
),

tipado as (
    select
        safe_cast(ano_campeonato as int64)                       as temporada,
        safe_cast(data as date)                                  as data_partida,
        safe_cast(safe_cast(rodada as float64) as int64)         as rodada,
        trim(time_mandante)                                      as mandante,
        trim(time_visitante)                                     as visitante,
        safe_cast(safe_cast(gols_mandante as float64) as int64)  as gols_mandante,
        safe_cast(safe_cast(gols_visitante as float64) as int64) as gols_visitante,
        trim(estadio)                                            as estadio,
        safe_cast(safe_cast(publico as float64) as int64)        as publico,
        'Campeonato.csv'                                         as fonte
    from fonte
)

select *
from tipado
where temporada between {{ var('temporada_inicio') }} and {{ var('temporada_fim') }} - 1
