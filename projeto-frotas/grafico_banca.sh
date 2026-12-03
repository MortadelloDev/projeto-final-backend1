#!/bin/bash

CSV_FILE="dataset_analitico.csv"

# [ERRO] Verifica se o CSV já foi gerado pelo exportar_dataset.sh
if [ ! -f "$CSV_FILE" ]; then
  echo -e "\033[1;31m[ERRO] Arquivo $CSV_FILE não encontrado. Rode ./exportar_dataset.sh primeiro.\033[0m"
  exit 1
fi

DATA_ATUAL=$(date "+%d/%m/%Y %H:%M:%S")

# [FLUXO] Processa o CSV e [TRANSF] desenha dois blocos analíticos (TIPO e STATUS)
awk -F',' -v data_hora="$DATA_ATUAL" '
NR==1 {
  # Identifica dinamicamente quais colunas são STATUS e TIPO no cabeçalho
  for (c = 1; c <= NF; c++) {
    col = $c;
    gsub(/"|\r| /, "", col);
    if (toupper(col) == "STATUS") idx_status = c;
    if (toupper(col) == "TIPO")   idx_tipo = c;
  }
  next;
}
{
  # Limpa aspas e quebra de linha
  val_status = (idx_status ? $idx_status : $(NF-1));
  val_tipo   = (idx_tipo   ? $idx_tipo   : $NF);

  gsub(/"|\r/, "", val_status);
  gsub(/"|\r/, "", val_tipo);

  if (val_tipo != "")   cont_tipo[val_tipo]++;
  if (val_status != "") cont_status[val_status]++;
  total++;
}
END {
  # Paleta de Cores ANSI
  ciano_b   = "\033[1;36m";
  verde_b   = "\033[1;32m";
  amarelo_b = "\033[1;33m";
  vermelho_b= "\033[1;31m";
  roxo_b    = "\033[1;35m";
  branco_b  = "\033[1;37m";
  cinza     = "\033[0;90m";
  reset     = "\033[0m";

  # Conta categorias únicas
  n_tipo = 0;
  for (t in cont_tipo) { n_tipo++; chaves_tipo[n_tipo] = t; }

  n_status = 0;
  for (s in cont_status) { n_status++; chaves_status[n_status] = s; }

  # Ordena TIPO decrescente
  for (i = 1; i <= n_tipo; i++) {
    for (j = i + 1; j <= n_tipo; j++) {
      if (cont_tipo[chaves_tipo[j]] > cont_tipo[chaves_tipo[i]]) {
        tmp = chaves_tipo[i]; chaves_tipo[i] = chaves_tipo[j]; chaves_tipo[j] = tmp;
      }
    }
  }

  # Ordena STATUS decrescente
  for (i = 1; i <= n_status; i++) {
    for (j = i + 1; j <= n_status; j++) {
      if (cont_status[chaves_status[j]] > cont_status[chaves_status[i]]) {
        tmp = chaves_status[i]; chaves_status[i] = chaves_status[j]; chaves_status[j] = tmp;
      }
    }
  }

  largura_max = 32;

  # ==================== CABEÇALHO GERAL ====================
  printf "\n%s╔══════════════════════════════════════════════════════════════════════════════╗%s\n", ciano_b, reset;
  printf "%s║%s  %sSUZANTOUR - PAINEL ANALÍTICO DE OPERAÇÕES E FROTA%s                          %s║%s\n", ciano_b, reset, branco_b, reset, ciano_b, reset;
  printf "%s╠══════════════════════════════════════════════════════════════════════════════╣%s\n", ciano_b, reset;
  printf "%s║%s  %sTotal de Operações:%s %-6d   %sTipos Ativos:%s %-5d   %sFonte:%s API REST v1       %s║%s\n", ciano_b, reset, cinza, branco_b, total, cinza, branco_b, n_tipo, cinza, verde_b, ciano_b, reset;

  # ==================== BLOCO 1: POR TIPO ====================
  printf "%s╠══════════════════════════════════════════════════════════════════════════════╣%s\n", ciano_b, reset;
  printf "%s║%s  %s[1] DISTRIBUIÇÃO POR TIPO DE OPERAÇÃO               QTD     PARTICIPAÇÃO%s   %s║%s\n", ciano_b, reset, branco_b, reset, ciano_b, reset;
  printf "%s╟──────────────────────────────────────────────────────────────────────────────╢%s\n", ciano_b, reset;

  for (k = 1; k <= n_tipo; k++) {
    tipo = chaves_tipo[k];
    qtd = cont_tipo[tipo];
    pct = (qtd / total) * 100;

    cor = roxo_b;
    if (tipo == "fretamento")         cor = verde_b;
    else if (tipo == "linha_regular") cor = ciano_b;
    else if (tipo == "rodoviario")    cor = amarelo_b;
    else if (tipo == "turismo")       cor = roxo_b;
    else if (tipo == "escolar")       cor = vermelho_b;

    cheios = int((pct / 100) * largura_max + 0.5);
    if (cheios < 1 && qtd > 0) cheios = 1;
    vazios = largura_max - cheios;

    b_cheia = ""; for (i = 0; i < cheios; i++) b_cheia = b_cheia "█";
    b_vazia = ""; for (i = 0; i < vazios; i++) b_vazia = b_vazia "░";

    printf "%s║%s  %s%-18s%s %s%s%s%s%s  %s%3d%s      %s%5.1f%%%s     %s║%s\n",
      ciano_b, reset, cor, toupper(tipo), reset,
      cor, b_cheia, cinza, b_vazia, reset,
      branco_b, qtd, reset, cor, pct, reset, ciano_b, reset;
  }

  # ==================== BLOCO 2: POR STATUS ====================
  printf "%s╠══════════════════════════════════════════════════════════════════════════════╣%s\n", ciano_b, reset;
  printf "%s║%s  %s[2] DISTRIBUIÇÃO POR STATUS DA OPERAÇÃO             QTD     PARTICIPAÇÃO%s   %s║%s\n", ciano_b, reset, branco_b, reset, ciano_b, reset;
  printf "%s╟──────────────────────────────────────────────────────────────────────────────╢%s\n", ciano_b, reset;

  for (k = 1; k <= n_status; k++) {
    st = chaves_status[k];
    qtd = cont_status[st];
    pct = (qtd / total) * 100;

    cor = roxo_b;
    if (st == "concluida" || st == "disponivel")     cor = verde_b;
    else if (st == "em_andamento" || st == "em_rota") cor = ciano_b;
    else if (st == "pendente")                        cor = amarelo_b;
    else if (st == "cancelada")                       cor = vermelho_b;

    cheios = int((pct / 100) * largura_max + 0.5);
    if (cheios < 1 && qtd > 0) cheios = 1;
    vazios = largura_max - cheios;

    b_cheia = ""; for (i = 0; i < cheios; i++) b_cheia = b_cheia "█";
    b_vazia = ""; for (i = 0; i < vazios; i++) b_vazia = b_vazia "░";

    printf "%s║%s  %s%-18s%s %s%s%s%s%s  %s%3d%s      %s%5.1f%%%s     %s║%s\n",
      ciano_b, reset, cor, toupper(st), reset,
      cor, b_cheia, cinza, b_vazia, reset,
      branco_b, qtd, reset, cor, pct, reset, ciano_b, reset;
  }

  # ==================== RODAPÉ ====================
  printf "%s╚══════════════════════════════════════════════════════════════════════════════╝%s\n", ciano_b, reset;
  printf "  %sLegenda:%s %s█%s Volume registrado   %s░%s Capacidade restante   %sAtualizado em:%s %s\n\n",
    cinza, reset, verde_b, cinza, cinza, cinza, cinza, reset, data_hora;
}' "$CSV_FILE"