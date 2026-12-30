#!/usr/bin/env bash
# Gera somente .env; não inicia containers nem sobrescreve uma instalação.
set -euo pipefail
cd "$(dirname "$0")"
host=${1:-}
if [[ ! "$host" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ || "$host" == localhost || "$host" == 127.* || "$host" == CHANGE_ME_HOST ]]; then
  echo "Uso: bash setup.sh IP_OU_DNS_DO_HOST (ex.: 192.168.1.50)" >&2
  echo "Use um endereço alcançável pelo navegador e pelos containers." >&2
  exit 1
fi
if [[ -e .env || -L .env ]]; then
  echo ".env já existe. Edite-o diretamente; nenhuma alteração realizada." >&2
  exit 1
fi
command -v openssl >/dev/null || { echo "Instale openssl." >&2; exit 1; }
umask 077
tmp=$(mktemp .env.tmp.XXXXXX)
trap 'rm -f "$tmp"' EXIT
while IFS= read -r line || [[ -n "$line" ]]; do
  case "$line" in
    LAB_HOST=*) printf 'LAB_HOST=%s\n' "$host" ;;
    CHATWOOT_SECRET_KEY_BASE=*) key=$(openssl rand -hex 64); printf '%s=%s\n' "${line%%=*}" "$key" ;;
    *_PASSWORD=CHANGE_ME|EVOLUTION_API_KEY=CHANGE_ME)
      key=$(openssl rand -hex 32); printf '%s=%s\n' "${line%%=*}" "$key" ;;
    *) printf '%s\n' "$line" ;;
  esac
done < .env.example > "$tmp"
ln "$tmp" .env
echo ".env criado. Confira as primeiras linhas e execute: docker compose up -d"
