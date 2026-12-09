# Análise do Campeonato Brasileiro (2007–2025)

Projeto de engenharia e análise de dados sobre o Campeonato Brasileiro na era dos pontos corridos. O pipeline transforma resultados de partidas em tabelas analíticas consumidas pelo Power BI e avalia a relação entre investimento, desempenho e liderança após a 8ª rodada.

## Estrutura

```text
Analise-Brasileirao/
├── dados/
│   ├── raw/                 fontes brutas e valores de mercado de 2025
│   └── processed/           tabelas geradas pelo pipeline
├── src/                     ETL, qualidade e estatística
├── dbt/                     versão BigQuery + dbt (staging → intermediate → marts)
├── tests/                   testes automatizados
├── notebooks/               instruções para exploração visual
├── img/                     imagens dos dashboards
├── documentacao.md          dicionário de dados
└── docs/                    desenho e decisões do pipeline
```

## Executar

Instale as dependências:

```bash
pip install -r requirements-dev.txt
```

Para uma execução estrita:

```bash
python -m src.pipeline
```

Essa execução interrompe o processo se houver temporada incompleta. Para gerar as saídas disponíveis e marcar as limitações:

```bash
python -m src.pipeline --allow-incomplete
```

Os testes podem ser executados com:

```bash
pytest -q
```

## Saídas

- `dados/processed/fato_desempenho.csv`: uma linha por clube e partida, com pontos, saldo, acumulados, posição na rodada e indicação de partida realizada.
- `dados/processed/investimento_vs_desempenho.csv`: desempenho final cruzado com valor médio de mercado.
- `dados/processed/tese_r8_guardiola.csv`: líder após a 8ª rodada, posição final e validade da inferência.

Os nomes dos três arquivos foram preservados para reduzir o trabalho de atualização no Power BI.

## Limitações conhecidas

- A fonte disponível não possui todos os jogos de 2024; essa temporada é marcada como incompleta e não entra nas inferências da tese da 8ª rodada.
- A partida Chapecoense × Atlético-MG de 2016 aparece sem placar na fonte. Ela permanece como partida não realizada, sem receber pontos artificialmente.
- Os valores de mercado de 2025 foram separados em `dados/raw/Investimento_2025.csv` porque foram obtidos manualmente e precisam de uma fonte/data de referência no acompanhamento do projeto.
- O arquivo `.pbix` não é versionado neste repositório. As medidas e cartões devem ser revisados no Power BI após a atualização dos CSVs.

## Dashboards

![Números do campeão](img/pag1.png)

![Investimento vs performance](img/pag2.png)

![Tese da 8ª rodada](img/pag3.png)

## Versão BigQuery + dbt

O mesmo pipeline em SQL modular, com camadas, testes e documentação no BigQuery: veja [dbt/README.md](dbt/README.md).

## Documentação

- [Dicionário de dados](documentacao.md)
- [Fontes e limitações](docs/fontes.md)
- [Desenho do pipeline](docs/superpowers/specs/2026-07-20-pipeline-brasileirao-design.md)
