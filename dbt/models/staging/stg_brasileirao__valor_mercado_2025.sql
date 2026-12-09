select
    safe_cast(temporada as int64)       as temporada,
    trim(time)                          as time_fonte,
    safe_cast(valor_mercado as float64) as valor_mercado
from {{ source('brasileirao_raw', 'investimento_2025') }}
