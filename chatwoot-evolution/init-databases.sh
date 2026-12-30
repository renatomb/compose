#!/bin/sh
# Executado pelo entrypoint oficial do PostgreSQL apenas no primeiro boot.
set -eu
psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v cw_password="$CHATWOOT_DB_PASSWORD" \
  -v evo_password="$EVOLUTION_DB_PASSWORD" <<'SQL'
CREATE ROLE chatwoot LOGIN PASSWORD :'cw_password';
CREATE ROLE evolution LOGIN PASSWORD :'evo_password';
CREATE DATABASE chatwoot OWNER chatwoot;
CREATE DATABASE evolution_db OWNER evolution;
REVOKE CONNECT ON DATABASE chatwoot FROM PUBLIC;
REVOKE CONNECT ON DATABASE evolution_db FROM PUBLIC;
GRANT CONNECT ON DATABASE chatwoot TO chatwoot;
GRANT CONNECT ON DATABASE evolution_db TO evolution;
\connect chatwoot
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS vector;
SQL
