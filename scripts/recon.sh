#!/usr/bin/env bash
# Script auxiliar de reconhecimento para o laboratório (uso educacional, ambiente isolado).
# Uso: ./recon.sh <IP_DO_ALVO>
# Execute SOMENTE contra VMs que você mesmo controla (Metasploitable 2 / DVWA em rede host-only).

set -euo pipefail

ALVO="${1:-}"
if [[ -z "$ALVO" ]]; then
  echo "Uso: $0 <IP_DO_ALVO>"
  exit 1
fi

echo "[*] Testando conectividade com $ALVO ..."
ping -c 3 "$ALVO" || { echo "[!] Alvo inacessível."; exit 1; }

echo "[*] Varredura de serviços e versões (Nmap) ..."
nmap -sV -p 21,22,80,139,445,3306 "$ALVO" -oN "nmap_${ALVO}.txt"

echo "[*] Enumeração SMB (enum4linux) ..."
enum4linux -U "$ALVO" || echo "[!] enum4linux não encontrado ou sem resultado."

echo "[+] Reconhecimento concluído. Resultados em nmap_${ALVO}.txt"
