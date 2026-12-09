"""Carrega os CSVs de dados/raw no BigQuery (dataset brasileirao_raw).

Camada raw = cópia fiel da fonte: todas as colunas como STRING.
Tipagem, limpeza e regras de negócio ficam nos modelos dbt.

Uso:
    gcloud auth application-default login
    python scripts/carregar_raw.py --project SEU_PROJETO_GCP
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import pandas as pd
from google.cloud import bigquery

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ))
from src.normalize import read_csv_robust, repair_mojibake  # noqa: E402

RAW_DIR = RAIZ / "dados" / "raw"
ARQUIVOS = {
    "campeonato": "Campeonato.csv",
    "investimento": "Investimento.csv",
    "investimento_2025": "Investimento_2025.csv",
    "brasileirao_full": "campeonato-brasileiro-full.csv",
    "brasileirao_gols": "campeonato-brasileiro-gols.csv",
}


def limpar_coluna(nome: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", str(nome).strip().lower()).strip("_")


def preparar(caminho: Path) -> pd.DataFrame:
    df = read_csv_robust(caminho, dtype=str, keep_default_na=False)
    df = df.loc[:, ~df.columns.astype(str).str.startswith("Unnamed")]
    df.columns = [limpar_coluna(c) for c in df.columns]
    df = df.loc[:, [c != "" for c in df.columns]]
    # Corrige mojibake (UTF-8 lido como latin-1) sem mudar mais nada do conteúdo.
    df = df.apply(lambda col: col.map(repair_mojibake))
    return df.replace({"": None})


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, help="ID do projeto GCP")
    parser.add_argument("--dataset", default="brasileirao_raw")
    parser.add_argument("--location", default="US")
    args = parser.parse_args()

    client = bigquery.Client(project=args.project)
    dataset = bigquery.Dataset(f"{args.project}.{args.dataset}")
    dataset.location = args.location
    client.create_dataset(dataset, exists_ok=True)

    for tabela, arquivo in ARQUIVOS.items():
        df = preparar(RAW_DIR / arquivo)
        schema = [bigquery.SchemaField(c, "STRING") for c in df.columns]
        config = bigquery.LoadJobConfig(schema=schema, write_disposition="WRITE_TRUNCATE")
        destino = f"{args.project}.{args.dataset}.{tabela}"
        client.load_table_from_dataframe(df, destino, job_config=config).result()
        print(f"{destino}: {len(df)} linhas")


if __name__ == "__main__":
    main()
