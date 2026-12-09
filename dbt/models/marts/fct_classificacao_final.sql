-- Classificação final de cada temporada (critérios: pontos, vitórias, saldo, gols pró).
with totais as (
    select
        temporada,
        time,
        sum(pontos)   as pontos,
        sum(saldo)    as saldo,
        sum(vitoria)  as vitoria,
        sum(gols_pro) as gols_pro
    from {{ ref('int_desempenho_por_time') }}
    group by 1, 2
)

select
    *,
    row_number() over (
        partition by temporada
        order by pontos desc, vitoria desc, saldo desc, gols_pro desc, time
    ) as rank_performance
from totais
