-- Valor de mercado da escalação titular em cada jogo, em formato longo (uma linha por clube e jogo).
with fonte as (
    select * from {{ source('brasileirao_raw', 'investimento') }}
),

mandantes as (
    select
        ano_campeonato as temporada,
        time_mandante as time_fonte,
        valor_equipe_titular_mandante as valor_mercado
    from fonte
),

visitantes as (
    select
        ano_campeonato,
        time_visitante,
        valor_equipe_titular_visitante
    from fonte
),

unificado as (
    select * from mandantes
    union all
    select * from visitantes
)

select
    safe_cast(temporada as int64)       as temporada,
    trim(time_fonte)                    as time_fonte,
    safe_cast(valor_mercado as float64) as valor_mercado
from unificado
