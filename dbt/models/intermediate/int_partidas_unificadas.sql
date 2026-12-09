-- Une histórico + temporada atual, padroniza nomes de clubes e cria um id estável por partida.
with historico as (
    select
        temporada, data_partida, rodada, mandante, visitante,
        gols_mandante, gols_visitante, estadio, fonte,
        cast(null as string) as partida_id_fonte
    from {{ ref('stg_brasileirao__partidas_historico') }}
),

atual as (
    select
        temporada, data_partida, rodada, mandante, visitante,
        gols_mandante, gols_visitante, estadio, fonte,
        partida_id_fonte
    from {{ ref('stg_brasileirao__partidas_2025') }}
),

partidas as (
    select * from historico
    union all
    select * from atual
),

de_para as (
    select * from {{ ref('de_para_times') }}
)

select
    coalesce(
        p.partida_id_fonte,
        substr(to_hex(sha1(concat(
            cast(p.temporada as string), '|', cast(p.rodada as string), '|',
            cast(p.data_partida as string), '|', p.mandante, '|', p.visitante
        ))), 1, 16)
    )                                          as partida_id,
    p.temporada,
    p.rodada,
    p.data_partida,
    coalesce(dm.time_canonico, p.mandante)     as mandante,
    coalesce(dv.time_canonico, p.visitante)    as visitante,
    p.gols_mandante,
    p.gols_visitante,
    p.gols_mandante is not null
        and p.gols_visitante is not null       as partida_realizada,
    p.estadio,
    p.fonte
from partidas as p
left join de_para as dm on dm.chave_time = {{ chave_time('p.mandante') }}
left join de_para as dv on dv.chave_time = {{ chave_time('p.visitante') }}
