-- Uma linha por clube e partida (mandante e visitante viram linhas separadas).
with partidas as (
    select * from {{ ref('int_partidas_unificadas') }}
),

por_time as (
    select
        partida_id, temporada, rodada, data_partida, fonte, partida_realizada,
        mandante as time, visitante as adversario,
        gols_mandante as gols_pro, gols_visitante as gols_contra,
        'casa' as casa_fora
    from partidas
    union all
    select
        partida_id, temporada, rodada, data_partida, fonte, partida_realizada,
        visitante, mandante,
        gols_visitante, gols_mandante,
        'fora'
    from partidas
)

select
    *,
    case
        when not partida_realizada then null
        when gols_pro > gols_contra then 3
        when gols_pro = gols_contra then 1
        else 0
    end                                                         as pontos,
    gols_pro - gols_contra                                      as saldo,
    cast(partida_realizada and gols_pro > gols_contra as int64) as vitoria,
    cast(partida_realizada and gols_pro = gols_contra as int64) as empate,
    cast(partida_realizada and gols_pro < gols_contra as int64) as derrota
from por_time
