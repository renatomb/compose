# Chatwoot — homelab RMB Informática

Exemplo de implantação self-hosted do **Chatwoot Community Edition**, para laboratório local com WhatsApp secundário e futuras integrações com Evolution API, n8n, Whisper e Jira.

## Componentes

- Chatwoot Rails (interface e API);
- Sidekiq (tarefas assíncronas);
- PostgreSQL 16 com pgvector;
- Redis com senha;
- volumes persistentes para dados e anexos.

A Evolution API, o n8n e o Whisper **não** estão incluídos nesta stack inicial. Serão integrados posteriormente, de forma modular.

## Instalação

Requer Docker Engine ou Docker Desktop e Compose V2. Clone o repositório e execute:

```bash
cd chatwoot
cp .env.example .env
mkdir -p postgres redis storage
```

Edite `.env` e substitua os placeholders de senha, `REDIS_URL` e `SECRET_KEY_BASE`. Gere uma chave Rails aleatória, por exemplo:

```bash
openssl rand -hex 64
```

Gere senhas distintas para PostgreSQL e Redis. **A senha no `REDIS_URL` precisa ser igual à `REDIS_PASSWORD`**; para evitar problemas com URL encoding, prefira gerar senha alfanumérica. O exemplo `localhost` funciona apenas com acesso local ao próprio host; para acesso externo, defina `FRONTEND_URL` com o endereço HTTPS real e configure um reverse proxy.

Inicialização do banco (executar uma vez na instalação):

```bash
docker compose config --quiet
docker compose up -d postgres redis
docker compose run --rm rails bundle exec rails db:chatwoot_prepare
docker compose up -d
docker compose ps
```

Interface local: <http://localhost:3000>. A porta é publicada apenas em `127.0.0.1` do host por padrão; **não estará acessível diretamente de outros computadores da LAN**. Para utilizar por outro dispositivo, empregue túnel SSH ou reverse proxy HTTPS autenticado. Antes de habilitar webhooks da Meta, configure URL pública HTTPS e valide o recebimento dos eventos.

> Atenção: `latest-ce` é uma referência mutável, conveniente no laboratório. Antes de produção, fixe uma versão CE validada e faça backup antes de atualizar.

## Operação

```bash
docker compose logs -f rails sidekiq
docker compose ps
docker compose down
```

PostgreSQL/Redis não publicam portas no host.

## Persistência, backup e migração

Os dados ficam em bind mounts relativos ao diretório do Compose:

- `./postgres`: banco PostgreSQL;
- `./redis`: persistência Redis (AOF);
- `./storage`: anexos, compartilhados entre Rails e Sidekiq.

Em Docker Desktop com WSL2, prefira manter a instalação no sistema de arquivos Linux do WSL, não em `/mnt/c`, para preservar permissões e desempenho.

Para backup físico consistente, pare a stack com `docker compose down` e copie o diretório completo da instalação (incluindo `.env`, os três diretórios de dados e o Compose). Preserve proprietários numéricos e permissões, por exemplo com `rsync -a --numeric-ids` executado com privilégios adequados. Proteja o backup, pois contém credenciais e dados de atendimento. Reinicie com `docker compose up -d`.

Para transferir ou restaurar em outro host, copie os mesmos arquivos para o destino, preservando permissões, utilize as mesmas versões das imagens (especialmente PostgreSQL) e execute `docker compose up -d`. Não inicialize um banco novo sobre dados restaurados. Ajuste a URL externa se necessário.

Para um backup lógico adicional do banco em execução:

```bash
mkdir -p backups
docker compose exec -T postgres pg_dump -U chatwoot -d chatwoot -Fc > backups/chatwoot.dump
```

O dump não inclui anexos, Redis ou configurações; não substitui o backup completo.

**Instalações criadas com o modelo anterior:** os named volumes existentes não são migrados automaticamente. Antes de atualizar o Compose, pare a stack antiga sem usar `down -v`, faça backup e copie os dados de `chatwoot_postgres_data`, `chatwoot_redis_data` e `chatwoot_chatwoot_storage` para `./postgres`, `./redis` e `./storage`, respectivamente, preservando permissões e proprietários. Não inicie a nova configuração com diretórios vazios se precisar preservar dados antigos. Mantenha os volumes originais até validar a restauração.

## Próximas etapas

1. Acessar interface e validar uso de memória.
2. Conectar número secundário (integração a definir).
3. Receber áudios e armazenar transcrição como nota privada.
4. Integrar n8n e transcritor Whisper local por API.
5. Classificação e abertura de tickets no Jira, com prevenção de duplicidade.

Este compose é um exemplo de laboratório, não uma implantação de produção auditada.
