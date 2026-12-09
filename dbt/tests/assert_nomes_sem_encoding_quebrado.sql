-- Nomes de clubes não podem ter mojibake (UTF-8 lido como latin-1).
select time
from {{ ref('dim_times') }}
where regexp_contains(time, r'Ã|Â|�')
