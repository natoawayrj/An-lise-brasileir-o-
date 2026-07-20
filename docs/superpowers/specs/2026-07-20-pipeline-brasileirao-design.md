# Design — Pipeline reproduzível do Brasileirão

## Objetivo

Transformar o ETL atual, concentrado em um notebook, em um pipeline modular e verificável, mantendo os três CSVs consumidos pelo Power BI:

- `dados/processed/fato_desempenho.csv`
- `dados/processed/investimento_vs_desempenho.csv`
- `dados/processed/tese_r8_guardiola.csv`

O pipeline deve falhar com mensagens claras quando a origem estiver incompleta ou inconsistente, em vez de esconder problemas com remoções silenciosas.

## Escopo

1. Criar módulos Python para leitura, normalização de clubes, transformação, validação e exportação.
2. Padronizar encoding, aliases e nomes de clubes.
3. Validar cardinalidade, temporadas, rodadas, partidas, placares, pontos e duplicidades.
4. Corrigir a definição de ranking e tornar os cálculos estatísticos coerentes com as hipóteses declaradas.
5. Remover instalações de pacotes de dentro do notebook e documentar dependências.
6. Criar testes automatizados de qualidade de dados.
7. Atualizar README e dicionário de dados com fontes, limitações e instruções de execução.
8. Remover somente artefatos redundantes ou gerados que não sejam necessários para executar o pipeline ou alimentar o Power BI.

O arquivo `.pbix` permanece fora do escopo de edição direta. As medidas e indicadores que exigirem revisão manual serão documentados.

## Arquitetura proposta

```text
dados/raw/                 entradas versionadas
src/
  config.py                caminhos e parâmetros
  normalize.py             encoding, aliases e tipos
  transform.py             tabela fato e agregações
  statistics.py            análises e intervalos de confiança
  quality.py               regras de qualidade
  pipeline.py              orquestração e CLI
tests/                     testes automatizados
notebooks/                 exploração e visualização
dados/processed/           saídas estáveis para o Power BI
```

O notebook deixará de ser a fonte principal de transformação. A execução canônica será feita pelo módulo de pipeline, enquanto o notebook consumirá as saídas processadas para análise e gráficos.

## Fluxo de dados

1. Ler as fontes brutas sem sobrescrevê-las.
2. Normalizar nomes de colunas, encoding, tipos e nomes de clubes.
3. Construir uma linha por time por partida, com pontos e saldo derivados do placar.
4. Calcular acumulados e classificação usando critérios consistentes: pontos, vitórias, saldo e gols marcados.
5. Integrar valores de mercado com origem e cobertura documentadas.
6. Gerar as três tabelas processadas.
7. Executar validações antes da escrita final.

## Qualidade e tratamento de erros

As regras mínimas incluem:

- 20 clubes por temporada completa;
- 38 rodadas e 380 partidas quando a temporada estiver completa;
- duas linhas por partida na tabela fato;
- nenhuma duplicidade pela chave de partida e clube;
- pontos compatíveis com o placar;
- clubes presentes no catálogo de aliases;
- ausência de nomes com mojibake;
- cobertura explícita de valores de mercado.

Fontes incompletas gerarão erro ou relatório de qualidade acionável. O pipeline não usará `drop_duplicates` como mecanismo genérico de correção.

## Estatística

O teste binomial será usado para proporções. Correlações serão acompanhadas de tamanho da amostra, intervalo de confiança e ressalva sobre a dependência entre clubes dentro da mesma temporada. A hipótese da 8ª rodada será descrita como “líder após a 8ª rodada termina campeão”, sem apresentá-la como teste completo da frase original de Guardiola.

## Verificação

Os testes cobrirão funções de normalização, cálculo de pontos, construção da fato, ranking, completude e geração das saídas. A execução final deverá produzir os CSVs esperados e um resumo de validação sem erros.
