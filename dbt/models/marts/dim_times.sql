-- Uma linha por clube que disputou o período analisado.
select
    time,
    min(temporada)            as primeira_temporada,
    max(temporada)            as ultima_temporada,
    count(distinct temporada) as temporadas_disputadas
from {{ ref('int_desempenho_por_time') }}
group by 1
