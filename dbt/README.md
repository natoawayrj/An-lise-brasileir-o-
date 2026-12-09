# Brasileirão no BigQuery com dbt

Versão em **Analytics Engineering** do pipeline deste repositório: os CSVs brutos são
carregados no BigQuery e transformados em camadas pelo dbt, com testes de qualidade e
documentação gerada automaticamente. As regras de negócio são as mesmas de `src/transform.py`.

## Arquitetura

```text
dados/raw/*.csv
   │  scripts/carregar_raw.py  (tudo STRING, corrige encoding)
   ▼
brasileirao_raw            ← sources
   ▼
staging       (views)      tipagem, renomeação, filtro de período
   ▼
intermediate  (views)      união das fontes, de-para de clubes, uma linha por clube/partida
   ▼
marts         (tables)     fatos e dimensões consumidos pelo BI
```

| Camada | Modelo | Grão |
|---|---|---|
| staging | `stg_brasileirao__partidas_historico` | partida (2007–2024) |
| staging | `stg_brasileirao__partidas_2025` | partida (2025) |
| staging | `stg_brasileirao__valor_mercado_jogos` / `_2025` | clube × jogo / clube |
| intermediate | `int_partidas_unificadas` | partida |
| intermediate | `int_desempenho_por_time` | clube × partida |
| intermediate | `int_valor_mercado_por_time` | clube × temporada |
| marts | `fct_desempenho` | clube × partida, com acumulados e posição na rodada |
| marts | `fct_classificacao_final` | clube × temporada |
| marts | `dim_temporadas`, `dim_times` | temporada / clube |
| marts | `mart_investimento_vs_desempenho` | clube × temporada |
| marts | `mart_tese_r8` | temporada |

O seed `de_para_times` padroniza nomes de clubes ("Sao Paulo FC", "São Paulo" → "São Paulo").

## Qualidade de dados

- **Testes genéricos** (`schema.yml`): `unique`, `not_null`, `accepted_values`, `relationships`,
  `dbt_utils.unique_combination_of_columns` e `accepted_range`.
- **Testes singulares** (`tests/`):
  - pontos coerentes com o placar;
  - cada partida tem exatamente um lado casa e um lado fora, com saldos espelhados;
  - nenhum nome de clube com encoding quebrado;
  - aviso (`severity: warn`) para temporadas incompletas. Hoje aparecem 2016 (Chapecoense × Atlético-MG sem placar) e 2024 (jogos faltando na fonte).

## Como rodar

Pré-requisitos: conta Google e projeto no GCP. O [BigQuery Sandbox](https://cloud.google.com/bigquery/docs/sandbox) é gratuito e não pede cartão.

```bash
cd dbt
python -m venv .venv && .venv/Scripts/activate      # Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt

gcloud auth application-default login
export GCP_PROJECT=seu-projeto-gcp                  # PowerShell: $env:GCP_PROJECT="seu-projeto-gcp"

python scripts/carregar_raw.py --project $GCP_PROJECT   # carrega a camada raw
cp profiles.yml.example ~/.dbt/profiles.yml

dbt deps          # instala dbt_utils
dbt build         # seeds + modelos + testes, na ordem do DAG
dbt docs generate && dbt docs serve   # documentação e lineage no navegador
```

Os datasets criados são `brasileirao_seeds`, `brasileirao_staging`, `brasileirao_intermediate` e `brasileirao_marts`.

> No Sandbox, as tabelas expiram em 60 dias e não existe DML. Por isso todos os modelos são
> `view` ou `table` (`CREATE OR REPLACE`), e nenhum é `incremental`.

## Visualização

Conecte o Looker Studio a `brasileirao_marts.fct_desempenho` e `mart_investimento_vs_desempenho`
(conector BigQuery nativo) ou aponte o Power BI para as mesmas tabelas.

## Validação contra o pipeline Python

Executado no BigQuery Sandbox em 09/12/2026: `dbt build` com **PASS=65, WARN=1, ERROR=0**.
Os marts foram comparados com os CSVs de `dados/processed`:

| Saída | Resultado |
|---|---|
| `fct_desempenho` × `fato_desempenho.csv` | 14.246 linhas nos dois; pontos, pontos acumulados e posição na rodada idênticos |
| `mart_investimento_vs_desempenho` × `investimento_vs_desempenho.csv` | 378 linhas nos dois; pontos, valor de mercado e rankings idênticos |
| `mart_tese_r8` × `tese_r8_guardiola.csv` | líder, campeão, posição final e tese idênticos nas 19 temporadas |

## Diferenças em relação ao pipeline Python

- O `partida_id` do histórico é um hash SHA-1 calculado no BigQuery. O valor não bate com o do CSV gerado pelo Python, mas a regra (temporada, rodada, data, clubes) é a mesma.
- Os intervalos de confiança da tese da 8ª rodada continuam em `src/statistics.py`. Estatística inferencial fica no Python; o dbt entrega a tabela base.
- `campeonato-brasileiro-gols.csv` já está declarado como source, mas ainda não alimenta nenhum mart (próximo passo: artilharia).
