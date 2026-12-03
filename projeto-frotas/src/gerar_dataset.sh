#!/bin/bash

# Configuração da API (Porta 3030 conforme seu server.js)
BASE_URL="http://localhost:3030"

echo "Iniciando Pipeline ETL..."

# ==========================================
# PIPELINE 1: VEÍCULOS
# ==========================================
# [FLUXO] Extract: Consome os dados brutos da rota /veiculos
JSON_VEICULOS=$(curl -s -f "$BASE_URL/veiculos")

if [ $? -eq 0 ] && [ -n "$JSON_VEICULOS" ]; then
  # [TRANSF] Transform & Load: Extrai cabeçalhos dinamicamente e gera CSV
  echo "$JSON_VEICULOS" | jq -r '
    (if type == "array" then . else (.veiculos // .dados // [.]) end) as $lista |
    if ($lista | length) > 0 then
      ($lista[0] | keys_unsorted) as $cols |
      ($cols | map(ascii_upcase) | @csv),
      ($lista[] | [.[ $cols[] ]] | @csv)
    else
      "AVISO: Lista de veiculos vazia"
    end
  ' > dataset_veiculos.csv
  echo "[OK] dataset_veiculos.csv gerado com sucesso!"
else
  # [ERRO] Falha na requisição ou servidor offline
  echo "[ERRO] Não foi possível acessar $BASE_URL/veiculos. Verifique se o servidor está rodando."
fi

# ==========================================
# PIPELINE 2: ENTREGAS
# ==========================================
# [FLUXO] Extract: Consome os dados brutos da rota /entregas
JSON_ENTREGAS=$(curl -s -f "$BASE_URL/entregas")

if [ $? -eq 0 ] && [ -n "$JSON_ENTREGAS" ]; then
  # [TRANSF] Transform & Load: Extrai cabeçalhos dinamicamente e gera CSV
  echo "$JSON_ENTREGAS" | jq -r '
    (if type == "array" then . else (.entregas // .dados // [.]) end) as $lista |
    if ($lista | length) > 0 then
      ($lista[0] | keys_unsorted) as $cols |
      ($cols | map(ascii_upcase) | @csv),
      ($lista[] | [.[ $cols[] ]] | @csv)
    else
      "AVISO: Lista de entregas vazia"
    end
  ' > dataset_entregas.csv
  echo "[OK] dataset_entregas.csv gerado com sucesso!"
else
  # [ERRO] Falha na requisição ou servidor offline
  echo "[ERRO] Não foi possível acessar $BASE_URL/entregas. Verifique se o servidor está rodando."
fi
