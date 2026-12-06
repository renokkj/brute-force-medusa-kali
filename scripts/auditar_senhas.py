#!/usr/bin/env python3
"""
auditar_senhas.py - Auditor DEFENSIVO de forca de senhas.

Uso educacional. Nao ataca nada: recebe uma lista de senhas (ex.: uma
politica, um export de usuarios de teste) e aponta quais seriam fracas e
facilmente quebradas por um ataque de forca bruta/dicionario. Serve para
exercitar a mitigacao "politica de senhas fortes" citada no README.

Uso:
    python3 auditar_senhas.py <arquivo_de_senhas> [--comuns <wordlist_comum>]

Ex.: python3 auditar_senhas.py ../wordlists/senhas.txt \\
         --comuns /usr/share/wordlists/rockyou.txt
"""
import argparse
import re
import sys

TAMANHO_MINIMO = 12


def classes_de_caractere(senha: str) -> int:
    """Conta quantas classes (minuscula, maiuscula, digito, simbolo) a senha usa."""
    classes = 0
    if re.search(r"[a-z]", senha):
        classes += 1
    if re.search(r"[A-Z]", senha):
        classes += 1
    if re.search(r"[0-9]", senha):
        classes += 1
    if re.search(r"[^A-Za-z0-9]", senha):
        classes += 1
    return classes


def carregar_comuns(caminho: str) -> set:
    try:
        with open(caminho, "r", encoding="utf-8", errors="ignore") as f:
            return {linha.strip() for linha in f if linha.strip()}
    except OSError as e:
        print(f"[!] Nao foi possivel ler a wordlist comum: {e}", file=sys.stderr)
        return set()


def auditar(caminho: str, comuns: set) -> int:
    fracas = 0
    total = 0
    with open(caminho, "r", encoding="utf-8", errors="ignore") as f:
        for senha in (l.strip() for l in f):
            if not senha:
                continue
            total += 1
            motivos = []
            if len(senha) < TAMANHO_MINIMO:
                motivos.append(f"curta (<{TAMANHO_MINIMO})")
            if classes_de_caractere(senha) < 3:
                motivos.append("pouca variedade de caracteres")
            if comuns and senha in comuns:
                motivos.append("consta em wordlist comum")
            if motivos:
                fracas += 1
                print(f"FRACA  {senha!r:30} -> {', '.join(motivos)}")

    print("\n--- Resumo ---")
    print(f"Senhas analisadas : {total}")
    print(f"Fracas            : {fracas}")
    print(f"Fortes            : {total - fracas}")
    if total:
        print(f"Percentual fraco  : {fracas * 100 // total}%")
    print("\nRecomendacao: minimo de 12 caracteres, 3+ classes de caractere,")
    print("proibir senhas vazadas e habilitar MFA.")
    return fracas


def main() -> None:
    parser = argparse.ArgumentParser(description="Auditor defensivo de forca de senhas.")
    parser.add_argument("arquivo", help="arquivo de senhas a auditar (uma por linha)")
    parser.add_argument("--comuns", help="wordlist de senhas comuns (ex.: rockyou.txt)")
    args = parser.parse_args()

    comuns = carregar_comuns(args.comuns) if args.comuns else set()
    auditar(args.arquivo, comuns)


if __name__ == "__main__":
    main()
