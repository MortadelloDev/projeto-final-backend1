#!/bin/bash

# ==============================================================================
# SUZANTOUR - CLIENTE CLI INTERATIVO PARA API DE GESTÃO DE FROTAS
# ==============================================================================

# Permite passar o IP como argumento (ex: ./painel_suzantour.sh 10.85.198.243)
HOST="${1:-localhost}"
PORTA="3030"
BASE_URL="http://${HOST}:${PORTA}"

# Paleta de Cores ANSI
CIANO_B="\033[1;36m"
VERDE_B="\033[1;32m"
AMARELO_B="\033[1;33m"
VERMELHO_B="\033[1;31m"
ROXO_B="\033[1;35m"
AZUL_B="\033[1;34m"
BRANCO_B="\033[1;37m"
CINZA="\033[0;90m"
RESET="\033[0m"

# Função para exibir JSON formatado (usa jq se instalado, senão exibe puro)
formatar_json() {
  if command -v jq &> /dev/null; then
    jq -C '.' 2>/dev/null || cat
  else
    cat
  fi
}

# Função para executar requisição e mostrar Status HTTP + Resposta
executar_requisicao() {
  local METODO="$1"
  local ROTA="$2"
  local PAYLOAD="$3"

  echo -e "\n${CINZA}──────────────────────────────────────────────────────────────────────────────${RESET}"
  echo -e "${BRANCO_B}REQUISIÇÃO:${RESET} ${AMARELO_B}${METODO}${RESET} ${CIANO_B}${BASE_URL}${ROTA}${RESET}"
  if [ -n "$PAYLOAD" ]; then
    echo -e "${BRANCO_B}BODY JSON :${RESET} ${CINZA}${PAYLOAD}${RESET}"
  fi
  echo -e "${CINZA}──────────────────────────────────────────────────────────────────────────────${RESET}"

  if [ -n "$PAYLOAD" ]; then
    RESPOSTA=$(curl -s -w "\n%{http_code}" -X "$METODO" "${BASE_URL}${ROTA}" \
      -H "Content-Type: application/json" \
      -d "$PAYLOAD")
  else
    RESPOSTA=$(curl -s -w "\n%{http_code}" -X "$METODO" "${BASE_URL}${ROTA}")
  fi

  HTTP_CODE=$(echo "$RESPOSTA" | tail -n1)
  CORPO=$(echo "$RESPOSTA" | sed '$d')

  if [[ "$HTTP_CODE" == "000" ]]; then
    echo -e "${VERMELHO_B}[ERRO DE CONEXÃO] Não foi possível alcançar ${BASE_URL}.${RESET}"
    echo -e "${CINZA}Verifique se o servidor Node está rodando ou se o IP está correto.${RESET}"
    return
  fi

  if [[ "$HTTP_CODE" =~ ^2 ]]; then
    echo -e "${VERDE_B}[STATUS HTTP ${HTTP_CODE} - SUCESSO]${RESET}\n"
  else
    echo -e "${VERMELHO_B}[STATUS HTTP ${HTTP_CODE} - ERRO]${RESET}\n"
  fi

  if [ -n "$CORPO" ]; then
    echo "$CORPO" | formatar_json
  else
    echo -e "${CINZA}(Sem conteúdo retornado no corpo da resposta)${RESET}"
  fi
}

# Função para reiniciar o servidor Node local
reiniciar_servidor() {
  echo -e "\n${AMARELO_B}--- REINICIANDO SERVIDOR NODE.JS ---${RESET}"

  if [[ "$HOST" != "localhost" && "$HOST" != "127.0.0.1" ]]; then
    echo -e "${VERMELHO_B}[AVISO] O host atual está apontando para um IP remoto (${HOST}).${RESET}"
    echo -e "${CINZA}O reinício só afeta o processo local desta máquina.${RESET}"
  fi

  # Localiza caminho do server.js
  SERVER_PATH=""
  if [ -f "src/server.js" ]; then
    SERVER_PATH="src/server.js"
  elif [ -f "server.js" ]; then
    SERVER_PATH="server.js"
  else
    echo -e "${VERMELHO_B}[ERRO] Arquivo server.js não encontrado na pasta atual ou em src/.${RESET}"
    return
  fi

  # Encerra processos antigos do server.js
  PIDS=$(pgrep -f "node.*server.js")
  if [ -n "$PIDS" ]; then
    echo -e "${CINZA}Encerrando processo(s) ativo(s) (PID: ${PIDS})...${RESET}"
    kill -9 $PIDS 2>/dev/null
    sleep 1
  fi

  # Inicia novo processo em background redirecionando saída para servidor.log
  echo -e "${CINZA}Iniciando ${SERVER_PATH} na porta ${PORTA}...${RESET}"
  nohup node "$SERVER_PATH" > servidor.log 2>&1 &
  NOVO_PID=$!
  sleep 1

  if kill -0 "$NOVO_PID" 2>/dev/null; then
    echo -e "${VERDE_B}[SUCESSO] Servidor reiniciado! Novo PID: ${NOVO_PID}${RESET}"
    echo -e "${CINZA}Logs em tempo real gravados em: servidor.log${RESET}"
  else
    echo -e "${VERMELHO_B}[ERRO] Falha ao iniciar o servidor. Verifique o arquivo servidor.log:${RESET}"
    cat servidor.log
  fi
}

pausar() {
  echo -e "\n${CINZA}Pressione [ENTER] para voltar ao menu...${RESET}"
  read -r
}

cabecalho() {
  clear
  echo -e "${CIANO_B}╔══════════════════════════════════════════════════════════════════════════════╗${RESET}"
  echo -e "${CIANO_B}║${RESET}  ${BRANCO_B}SUZANTOUR — CENTRAL DE COMANDO E REQUISIÇÕES HTTP (API REST)${RESET}                ${CIANO_B}║${RESET}"
  echo -e "${CIANO_B}╠══════════════════════════════════════════════════════════════════════════════╣${RESET}"
  echo -e "${CIANO_B}║${RESET}  ${CINZA}Servidor Alvo:${RESET} ${VERDE_B}${BASE_URL}${RESET}                                        ${CIANO_B}║${RESET}"
  echo -e "${CIANO_B}╚══════════════════════════════════════════════════════════════════════════════╝${RESET}"
}

# Loop Principal
while true; do
  cabecalho
  echo -e "\n  ${AZUL_B}▶ MÓDULO DE VEÍCULOS (FROTA)${RESET}"
  echo -e "  ${VERDE_B}[1]${RESET}  ${BRANCO_B}GET${RESET}    — Listar todos os veículos (ou filtrar por tipo/status)"
  echo -e "  ${VERDE_B}[2]${RESET}  ${BRANCO_B}GET${RESET}    — Buscar veículo específico por ID"
  echo -e "  ${AMARELO_B}[3]${RESET}  ${BRANCO_B}POST${RESET}   — Cadastrar novo veículo na frota"
  echo -e "  ${ROXO_B}[4]${RESET}  ${BRANCO_B}PUT${RESET}    — Atualizar veículo existente (status, tipo, placa, modelo)"
  echo -e "  ${VERMELHO_B}[5]${RESET}  ${BRANCO_B}DELETE${RESET} — Remover veículo da frota"

  echo -e "\n  ${AZUL_B}▶ MÓDULO DE OPERAÇÕES / ENTREGAS${RESET}"
  echo -e "  ${VERDE_B}[6]${RESET}  ${BRANCO_B}GET${RESET}    — Listar todas as operações (ou filtrar por tipo/status)"
  echo -e "  ${AMARELO_B}[7]${RESET}  ${BRANCO_B}POST${RESET}   — Registrar nova operação / viagem"
  echo -e "  ${ROXO_B}[8]${RESET}  ${BRANCO_B}PUT${RESET}    — Atualizar operação existente"
  echo -e "  ${VERMELHO_B}[9]${RESET}  ${BRANCO_B}DELETE${RESET} — Excluir operação"

  echo -e "\n  ${AZUL_B}▶ ANALÍTICO & CONFIGURAÇÃO${RESET}"
  echo -e "  ${CIANO_B}[10]${RESET} Atualizar CSV e abrir Dashboard Gráfico"
  echo -e "  ${CIANO_B}[11]${RESET} Alterar IP do Servidor (Atual: ${HOST})"
  echo -e "  ${AMARELO_B}[12]${RESET} Reiniciar Servidor Node.js (Resetar base em memória)"
  echo -e "  ${CINZA}[0]  Sair${RESET}"

  echo -e "\n${CIANO_B}══════════════════════════════════════════════════════════════════════════════${RESET}"
  echo -ne "${BRANCO_B}Escolha uma opção: ${RESET}"
  read -r OPCAO

  case $OPCAO in
    1)
      echo -ne "\n${CINZA}Filtrar por tipo (ex: rodoviario, urbano, fretamento) [ENTER para todos]: ${RESET}"
      read -r F_TIPO
      echo -ne "${CINZA}Filtrar por status (ex: disponivel, em_rota) [ENTER para todos]: ${RESET}"
      read -r F_STATUS
      QUERY=""
      [ -n "$F_TIPO" ] && QUERY="tipo=${F_TIPO}"
      if [ -n "$F_STATUS" ]; then
        [ -n "$QUERY" ] && QUERY="${QUERY}&status=${F_STATUS}" || QUERY="status=${F_STATUS}"
      fi
      [ -n "$QUERY" ] && ROTA="/veiculos?${QUERY}" || ROTA="/veiculos"
      executar_requisicao "GET" "$ROTA"
      pausar
      ;;

    2)
      echo -ne "\n${BRANCO_B}Digite o ID do veículo: ${RESET}"
      read -r ID_V
      executar_requisicao "GET" "/veiculos/${ID_V}"
      pausar
      ;;

    3)
      echo -e "\n${AMARELO_B}--- CADASTRAR NOVO VEÍCULO ---${RESET}"
      echo -ne "${BRANCO_B}Placa (ex: SUZ-9090): ${RESET}"
      read -r PLACA
      echo -ne "${BRANCO_B}Modelo (ex: Marcopolo G8): ${RESET}"
      read -r MODELO
      echo -ne "${BRANCO_B}Tipo (urbano / rodoviario / fretamento / turismo / escolar): ${RESET}"
      read -r TIPO
      echo -ne "${BRANCO_B}Status (disponivel / em_rota / manutencao) [Padrão: disponivel]: ${RESET}"
      read -r STATUS
      STATUS="${STATUS:-disponivel}"
      TIPO="${TIPO:-urbano}"
      JSON="{\"placa\": \"${PLACA}\", \"modelo\": \"${MODELO}\", \"tipo\": \"${TIPO}\", \"status\": \"${STATUS}\"}"
      executar_requisicao "POST" "/veiculos" "$JSON"
      pausar
      ;;

    4)
      echo -e "\n${ROXO_B}--- ATUALIZAR VEÍCULO (PUT) ---${RESET}"
      echo -ne "${BRANCO_B}ID do veículo a atualizar: ${RESET}"
      read -r ID_V
      echo -ne "${CINZA}Nova Placa [ENTER para manter]: ${RESET}"
      read -r PLACA
      echo -ne "${CINZA}Novo Modelo [ENTER para manter]: ${RESET}"
      read -r MODELO
      echo -ne "${CINZA}Novo Tipo (urbano / rodoviario / fretamento / turismo / escolar) [ENTER para manter]: ${RESET}"
      read -r TIPO
      echo -ne "${CINZA}Novo Status (disponivel / em_rota / manutencao) [ENTER para manter]: ${RESET}"
      read -r STATUS

      CAMPOS=()
      [ -n "$PLACA" ]  && CAMPOS+=("\"placa\": \"${PLACA}\"")
      [ -n "$MODELO" ] && CAMPOS+=("\"modelo\": \"${MODELO}\"")
      [ -n "$TIPO" ]   && CAMPOS+=("\"tipo\": \"${TIPO}\"")
      [ -n "$STATUS" ] && CAMPOS+=("\"status\": \"${STATUS}\"")

      IFS=,
      JSON="{${CAMPOS[*]}}"
      unset IFS
      executar_requisicao "PUT" "/veiculos/${ID_V}" "$JSON"
      pausar
      ;;

    5)
      echo -e "\n${VERMELHO_B}--- DELETAR VEÍCULO ---${RESET}"
      echo -ne "${BRANCO_B}ID do veículo para remover: ${RESET}"
      read -r ID_V
      executar_requisicao "DELETE" "/veiculos/${ID_V}"
      pausar
      ;;

    6)
      echo -ne "\n${CINZA}Filtrar por tipo (fretamento, linha_regular, rodoviario, turismo, escolar) [ENTER para todos]: ${RESET}"
      read -r F_TIPO
      echo -ne "${CINZA}Filtrar por status (concluida, em_andamento, pendente) [ENTER para todos]: ${RESET}"
      read -r F_STATUS
      QUERY=""
      [ -n "$F_TIPO" ] && QUERY="tipo=${F_TIPO}"
      if [ -n "$F_STATUS" ]; then
        [ -n "$QUERY" ] && QUERY="${QUERY}&status=${F_STATUS}" || QUERY="status=${F_STATUS}"
      fi
      [ -n "$QUERY" ] && ROTA="/entregas?${QUERY}" || ROTA="/entregas"
      executar_requisicao "GET" "$ROTA"
      pausar
      ;;

    7)
      echo -e "\n${AMARELO_B}--- NOVA OPERAÇÃO / VIAGEM ---${RESET}"
      echo -ne "${BRANCO_B}ID do Veículo (ex: 1, 2, 3): ${RESET}"
      read -r V_ID
      echo -ne "${BRANCO_B}Destino (ex: Terminal Santo André): ${RESET}"
      read -r DESTINO
      echo -ne "${BRANCO_B}Tipo (fretamento / linha_regular / rodoviario / turismo / escolar): ${RESET}"
      read -r TIPO
      echo -ne "${BRANCO_B}Status (pendente / em_andamento / concluida) [Padrão: pendente]: ${RESET}"
      read -r STATUS
      STATUS="${STATUS:-pendente}"
      TIPO="${TIPO:-fretamento}"
      JSON="{\"veiculoId\": ${V_ID:-1}, \"enderecoDestino\": \"${DESTINO}\", \"tipo\": \"${TIPO}\", \"status\": \"${STATUS}\"}"
      executar_requisicao "POST" "/entregas" "$JSON"
      pausar
      ;;

    8)
      echo -e "\n${ROXO_B}--- ATUALIZAR OPERAÇÃO (PUT) ---${RESET}"
      echo -ne "${BRANCO_B}ID da operação a atualizar: ${RESET}"
      read -r ID_E
      echo -ne "${CINZA}Novo Destino [ENTER para manter]: ${RESET}"
      read -r DESTINO
      echo -ne "${CINZA}Novo Tipo [ENTER para manter]: ${RESET}"
      read -r TIPO
      echo -ne "${CINZA}Novo Status (pendente / em_andamento / concluida) [ENTER para manter]: ${RESET}"
      read -r STATUS

      CAMPOS=()
      [ -n "$DESTINO" ] && CAMPOS+=("\"enderecoDestino\": \"${DESTINO}\"")
      [ -n "$TIPO" ]    && CAMPOS+=("\"tipo\": \"${TIPO}\"")
      [ -n "$STATUS" ]  && CAMPOS+=("\"status\": \"${STATUS}\"")

      IFS=,
      JSON="{${CAMPOS[*]}}"
      unset IFS
      executar_requisicao "PUT" "/entregas/${ID_E}" "$JSON"
      pausar
      ;;

    9)
      echo -e "\n${VERMELHO_B}--- DELETAR OPERAÇÃO ---${RESET}"
      echo -ne "${BRANCO_B}ID da operação para remover: ${RESET}"
      read -r ID_E
      executar_requisicao "DELETE" "/entregas/${ID_E}"
      pausar
      ;;

    10)
      echo ""
      if [ -f "./exportar_dataset.sh" ] && [ -f "./grafico_banca.sh" ]; then
        ./exportar_dataset.sh && ./grafico_banca.sh
      else
        echo -e "${VERMELHO_B}[ERRO] Scripts exportar_dataset.sh ou grafico_banca.sh não encontrados nesta pasta.${RESET}"
      fi
      pausar
      ;;

    11)
      echo -ne "\n${BRANCO_B}Digite o novo IP do servidor (ex: 10.85.198.243 ou localhost): ${RESET}"
      read -r NOVO_HOST
      if [ -n "$NOVO_HOST" ]; then
        HOST="$NOVO_HOST"
        BASE_URL="http://${HOST}:${PORTA}"
      fi
      ;;

    12)
      reiniciar_servidor
      pausar
      ;;

    0)
      echo -e "\n${CIANO_B}Encerrando Central de Comando Suzantour. Até logo!${RESET}\n"
      exit 0
      ;;

    *)
      echo -e "\n${VERMELHO_B}Opção inválida!${RESET}"
      sleep 1
      ;;
  esac
done