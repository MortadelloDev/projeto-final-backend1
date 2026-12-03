#!/bin/bash

CSV_FILE="dataset_analitico.csv"

# [ERRO] Verifica se o CSV já foi gerado pelo exportar_dataset.sh
if [ ! -f "$CSV_FILE" ]; then
  echo -e "\033[1;31m[ERRO] Arquivo $CSV_FILE não encontrado. Rode ./exportar_dataset.sh primeiro.\033[0m"
  exit 1
fi

echo -e "\033[1;36m========================================================================\033[0m"
echo -e "\033[1;37m           DASHBOARD ANALÍTICO - ENTREGAS & VEÍCULOS\033[0m"
echo -e "\033[1;36m========================================================================\033[0m"

# [FLUXO] Lê o dataset CSV e [TRANSF] agrupa por status desenhando barras grandes e coloridas
awk -F',' 'NR>1 {
  gsub(/"|\r/, "", $NF);
  contagem[$NF]++;
  total++;
}
END {
  # Códigos de cores ANSI
  verde   = "\033[1;32m";
  amarelo = "\033[1;33m";
  ciano   = "\033[1;36m";
  vermelho= "\033[1;31m";
  roxo    = "\033[1;35m";
  reset   = "\033[0m";

  for (status in contagem) {
    # Define a cor de acordo com o status
    cor = roxo;
    if (status == "concluida" || status == "disponivel") cor = verde;
    else if (status == "em_andamento" || status == "em_rota") cor = ciano;
    else if (status == "pendente") cor = amarelo;
    else if (status == "cancelada") cor = vermelho;

    pct = (contagem[status] / total) * 100;
    largura = contagem[status] * 10; # Multiplica por 10 para deixar a barra bem grande

    printf "%s%-16s%s | %s", cor, status, reset, cor;
    for (i=0; i<largura; i++) printf "█";
    printf "%s (%d | %.0f%%)\n\n", reset, contagem[status], pct;
  }
  printf "\033[1;37mTotal de registros analisados: %d\033[0m\n", total;
}' "$CSV_FILE"

echo -e "\033[1;36m========================================================================\033[0m"