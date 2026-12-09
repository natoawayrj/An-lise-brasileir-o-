-- Fato principal: uma linha por clube e partida, com acumulados e posição na rodada.
-- Equivale a dados/processed/fato_desempenho.csv do pipeline Python.
with desempenho as (
    select * from {{ ref('int_desempenho_por_time') }}
),

acumulado as (
    select
        *,
        sum(coalesce(pontos, 0))   over janela as pontos_acum,
        sum(vitoria)               over janela as vitorias_acum,
        sum(coalesce(saldo, 0))    over janela as saldo_acum,
        sum(coalesce(gols_pro, 0)) over janela as gols_pro_acum
    from desempenho
    window janela as (
        partition by temporada, time
        order by rodada, data_partida, partida_id
        rows between unbounded preceding and current row
    )
),

tabela_rodada as (
    select
        temporada, rodada, time,
        max(pontos_acum)   as pontos_acum,
        max(vitorias_acum) as vitorias_acum,
        max(saldo_acum)    as saldo_acum,
        max(gols_pro_acum) as gols_pro_acum
    from acumulado
    group by 1, 2, 3
),

posicoes as (
    select
        temporada, rodada, time,
        row_number() over (
            partition by temporada, rodada
            order by pontos_acum desc, vitorias_acum desc, saldo_acum desc, gols_pro_acum desc, time
        ) as posicao_rodada
    from tabela_rodada
)

select
    a.partida_id,
    a.data_partida,
    a.rodada,
    a.temporada,
    a.time,
    a.adversario,
    a.gols_pro,
    a.gols_contra,
    a.pontos,
    a.casa_fora,
    a.saldo,
    a.vitoria,
    a.empate,
    a.derrota,
    a.pontos_acum,
    a.vitorias_acum,
    a.saldo_acum,
    p.posicao_rodada,
    cast(a.partida_realizada as int64) as partida_realizada,
    a.fonte
from acumulado as a
left join posicoes as p using (temporada, rodada, time)
