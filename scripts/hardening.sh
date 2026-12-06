#!/usr/bin/env bash
# hardening.sh - Aplica/boas praticas de defesa contra forca bruta em um host Linux.
# Uso educacional. Rode com sudo em um host de TESTE que voce administra.
# Objetivo: demonstrar, na pratica, as mitigacoes citadas no README.

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "[!] Rode como root (sudo $0)."
  exit 1
fi

echo "[*] 1/3 - Instalando e configurando fail2ban (bloqueio apos tentativas)..."
apt-get update -y >/dev/null 2>&1 || true
apt-get install -y fail2ban >/dev/null 2>&1 || { echo "[!] Nao foi possivel instalar fail2ban."; }

cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 3

[sshd]
enabled = true

[vsftpd]
enabled = true
EOF
systemctl enable --now fail2ban 2>/dev/null || true
echo "    -> jail.local escrito: 3 tentativas em 10min = ban de 1h."

echo "[*] 2/3 - Verificando SMB (recomendacoes)..."
echo "    -> Desative SMBv1 e exija assinatura (SMB signing) no /etc/samba/smb.conf:"
echo "       [global]"
echo "       server min protocol = SMB2"
echo "       server signing = mandatory"

echo "[*] 3/3 - Verificando FTP (recomendacoes)..."
echo "    -> Prefira SFTP/FTPS. Em vsftpd, desative acesso anonimo:"
echo "       anonymous_enable=NO"

echo
echo "[+] Hardening basico aplicado/relatado. Complemente com:"
echo "    - Politica de senhas fortes + MFA"
echo "    - Rate limiting / WAF nas aplicacoes web"
echo "    - Monitoramento (SIEM/IDS) e revisao de logs de autenticacao"
