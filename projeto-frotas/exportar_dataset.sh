#!/bin/bash

# [FLUXO] Definindo endpoint de origem (Porta 3030) e arquivo CSV de destino
API_URL="http://localhost:3030/entregas"
CSV_OUT="dataset_analitico.csv"

echo "[FLUXO] Extraindo dados brutos da API..."
DADOS_JSON=$(curl -s "$API_URL")

# [ERRO] Verificando se a API respondeu com conteúdo válido
if [ -z "$DADOS_JSON" ] || [ "$DADOS_JSON" == "[]" ]; then
  echo "[ERRO] Falha na extração: API offline ou sem registros."
  exit 1
fi

# [TRANSF] Convertendo JSON para formato tabular CSV usando jq
echo "[TRANSF] Transformando JSON em CSV..."
echo "$DADOS_JSON" | jq -r '
  (if type == "array" then . else (.entregas // .dados // [.]) end) as $lista |
  ($lista[0] | keys_unsorted) as $cols |
  ($cols | map(ascii_upcase) | @csv),
  ($lista[] | [ .[ $cols[] ] ] | @csv)
' > "$CSV_OUT"

echo "[SUCESSO] Dataset gerado em $CSV_OUT:"
cat "$CSV_OUT"