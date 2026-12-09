-- Falha se alguma partida realizada tiver pontos diferentes do que o placar indica.
select *
from {{ ref('fct_desempenho') }}
where partida_realizada = 1
  and pontos != case
      when gols_pro > gols_contra then 3
      when gols_pro = gols_contra then 1
      else 0
  end
