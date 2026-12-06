#!/usr/bin/env bash
# gerar_relatorio.sh - Consolida as evidencias do laboratorio em um relatorio Markdown.
# Uso educacional, ambiente isolado. Nao executa nenhum ataque: apenas le arquivos
# de saida ja gerados (nmap, logs do Medusa) e monta um resumo.
#
# Uso: ./gerar_relatorio.sh [pasta_de_evidencias]   (padrao: ../images)

set -euo pipefail

DIR="${1:-../images}"
OUT="relatorio_$(date +%Y%m%d_%H%M%S).md"

{
  echo "# Relatorio do Laboratorio - Brute Force (Medusa/Kali)"
  echo
  echo "Gerado em: $(date '+%d/%m/%Y %H:%M')"
  echo "Pasta de evidencias: \`$DIR\`"
  echo

  echo "## Servicos encontrados (nmap)"
  echo
  if ls "$DIR"/nmap_*.txt >/dev/null 2>&1; then
    echo '```'
    grep -hE "open" "$DIR"/nmap_*.txt 2>/dev/null || echo "Nenhuma porta aberta encontrada nos arquivos nmap_*.txt"
    echo '```'
  else
    echo "_Nenhum arquivo nmap_*.txt encontrado em $DIR._"
  fi
  echo

  echo "## Credenciais validas (logs do Medusa)"
  echo
  if ls "$DIR"/*.log >/dev/null 2>&1; then
    echo '```'
    grep -hE "ACCOUNT FOUND|SUCCESS" "$DIR"/*.log 2>/dev/null || echo "Nenhum ACCOUNT FOUND registrado."
    echo '```'
  else
    echo "_Nenhum arquivo .log encontrado em $DIR._"
  fi
  echo

  echo "## Observacao"
  echo
  echo "Toda a coleta foi feita em laboratorio isolado (host-only), contra VMs"
  echo "propositalmente vulneraveis (Metasploitable 2 / DVWA). Veja as mitigacoes"
  echo "recomendadas no README do projeto."
} > "$OUT"

echo "[+] Relatorio gerado: $OUT"
