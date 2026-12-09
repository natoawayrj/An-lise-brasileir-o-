-- Cada partida precisa aparecer exatamente duas vezes (casa e fora) com placares espelhados.
select partida_id
from {{ ref('fct_desempenho') }}
group by partida_id
having count(*) != 2
    or countif(casa_fora = 'casa') != 1
    or sum(coalesce(saldo, 0)) != 0
