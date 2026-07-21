import pandas as pd

from src.normalize import canonicalize_team, canonicalize_team_series


def test_canonicalize_team_repairs_encoding_and_aliases():
    assert canonicalize_team("AmÃ©rica-RN") == "América-RN"
    assert canonicalize_team("Atlético-MG") == "Atlético-MG"
    assert canonicalize_team("Botafogo-RJ") == "Botafogo"
    assert canonicalize_team("Vasco da Gama") == "Vasco"


def test_canonicalize_series_preserves_string_dtype():
    result = canonicalize_team_series(pd.Series(["Sao Paulo", "Gremio"]))
    assert result.tolist() == ["São Paulo", "Grêmio"]
    assert str(result.dtype) == "string"

