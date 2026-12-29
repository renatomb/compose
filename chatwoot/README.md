# Chatwoot — laboratório self-hosted

Chatwoot Community Edition (v4.21.0-ce), Rails, Sidekiq, PostgreSQL 16 com pgvector e Redis. Interface e API na porta 3000; não precisa de proxy reverso, domínio público, SMTP ou serviços externos para iniciar o laboratório. Os bancos não publicam portas no host.

## 1. Instalação nova

Requer Docker Engine ou Docker Desktop, Compose V2 e shell Bash com OpenSSL (Linux/WSL2). Copie ou clone este diretório e execute dentro dele:

```bash
# Gera as três credenciais uma única vez, sem sobrescrever um .env existente.
if [ ! -e .env ]; then
  (
    set -eu
    umask 077
    secret=$(openssl rand -hex 64)
    pg=$(openssl rand -hex 24)
    redis=$(openssl rand -hex 24)
    sed -e "s/^SECRET_KEY_BASE=.*/SECRET_KEY_BASE=$secret/" \
        -e "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$pg/" \
        -e "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$redis/" .env.example > .env
  )
fi
mkdir -p postgres redis storage
```

O Compose já fornece o endereço do Redis e lê sua senha separadamente (Rails, Sidekiq e Redis usam a mesma variável). Não repita nenhuma senha. Mantenha as chaves geradas ao atualizar ou restaurar.

### Escolha o endereço antes de iniciar

Para testar **só o Chatwoot** no navegador da máquina que roda Docker, o padrão `FRONTEND_URL=http://localhost:3000` já serve. Para usar pela LAN, VPN ou integrar com Evolution, edite `FRONTEND_URL` em `.env`. Exemplos:

| Acesso | FRONTEND_URL |
| --- | --- |
| LAN | `http://192.168.1.50:3000` |
| VPN | `http://100.64.10.20:3000` |
| DNS interno | `http://chatwoot.lab.example:3000` |

Use o seu endereço real, alcançável também pelos containers de integração. A porta do host é `CHATWOOT_PORT`, publicada em todas as interfaces por padrão; controle o acesso com firewall/LAN/VPN. Não é necessário abrir NAT ou publicar na internet. HTTP está habilitado para a rede de laboratório (`FORCE_SSL=false`); utilize HTTPS para acesso não confiável.

`SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` no exemplo habilita webhooks e outras requisições SafeFetch para endereços privados, inclusive IPs da VPN. É proposital neste laboratório e corrige a rejeição `Hostname '...' has no public ip addresses`. Esta é uma opção oficial do Chatwoot [introduzida por #14548](https://github.com/chatwoot/chatwoot/pull/14548), não uma liberação por hostname: reduz a proteção SSRF para **toda** a instância. Use apenas em rede e com usuários confiáveis; não encaminhe a porta para a internet. Em produção ou instância acessível a terceiros, reavalie e use `false` com destinos adequados. `localhost` dentro do container continua sendo o próprio container, não a Evolution.

### Subir

```bash
docker compose config --quiet
docker compose up -d --wait postgres redis
docker compose run --rm rails bundle exec rails db:chatwoot_prepare
docker compose up -d
docker compose ps
```

Abra o endereço que definiu acima, por exemplo http://192.168.1.50:3000. Na primeira instalação o Chatwoot abre o assistente para criar a conta e o administrador (cadastro público de outras contas permanece desabilitado). Entre com o e-mail e senha que acabou de criar. Não precisa configurar e-mail para essa conta inicial.

Se a interface ainda estiver iniciando, acompanhe `docker compose logs -f rails sidekiq`. Para a integração com WhatsApp, siga o [passo a passo da Evolution API](../evolution-api/README.md#3-integrar-com-chatwoot). Não crie manualmente um inbox de WhatsApp antes: a Evolution cria um inbox do tipo API.

## 2. Atualizar uma instalação que já existe

Não sobrescreva `.env` nem altere senhas, chaves ou nomes de banco. Faça backup antes de atualizar. Se estiver usando o modelo anterior com bind mounts, mantenha `./postgres`, `./redis` e `./storage`.

- Ajuste `FRONTEND_URL` para o IP/DNS escolhido. Em `.env`, acrescente ou ajuste `FORCE_SSL=false` e `SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` para o laboratório.
- Remova a linha antiga `REDIS_URL` com a senha embutida; o Compose agora usa `REDIS_URL=redis://redis:6379` com `REDIS_PASSWORD` separado. Mantenha a senha original.
- Fixe `CHATWOOT_VERSION` na versão em uso (o exemplo atual é v4.21.0-ce). Não faça downgrade de um banco já migrado. Ao mudar a versão da aplicação, siga o procedimento de atualização com backup e `db:chatwoot_prepare`.
- Se a caixa de entrada já existe, confira a URL do webhook na configuração desse inbox: ela deve apontar para o endereço da Evolution alcançável pelo Sidekiq, não para localhost.
- Aplique com `docker compose config --quiet` e `docker compose up -d` (recria serviços com a nova configuração). Não precisa preparar o banco novamente se a versão não mudou.

### Instalação que ainda usa named volumes (modelo mais antigo)

Antes de substituir a configuração, execute `docker compose down` **sem** `-v`. Preserve `.env` e as versões das imagens em uso. Com o novo modelo e os containers antigos parados, execute:

```bash
bash migrate-volumes.sh
docker compose config --quiet
docker compose up -d
```

O script copia os volumes `chatwoot_postgres_data`, `chatwoot_redis_data` e `chatwoot_chatwoot_storage` para os bind mounts, sem remover os originais. Se usou outro nome de projeto, passe-o ao script: `bash migrate-volumes.sh meu-projeto`. O script recusa copiar se um volume não existir, estiver em uso ou se um diretório de destino já existir. Mova diretórios de destino antigos para fora do caminho (preserve os dados) antes de executar. Não execute a migração em uma instalação que já utiliza os bind mounts.

## 3. Backup e transferência

```text
chatwoot/
├── docker-compose.yml
├── .env
├── postgres/   # banco e configuração PostgreSQL
├── redis/      # persistência AOF/RDB
└── storage/    # anexos compartilhados entre Rails e Sidekiq
```

Para backup físico consistente: `docker compose down`, copie o diretório inteiro (incluindo o .env) com uma ferramenta que preserve os proprietários numéricos, permissões e links, por exemplo `sudo rsync -aH --numeric-ids ./ /caminho/backup/chatwoot/`, depois `docker compose up -d`. No destino, restaure os mesmos arquivos e versões das imagens, ajuste a URL e execute `docker compose up -d`. Não inicialize um novo banco sobre dados restaurados. Proteja a cópia, que inclui credenciais e mensagens. Um dump lógico complementar:

```bash
mkdir -p backups
docker compose exec -T postgres pg_dump -U chatwoot -d chatwoot -Fc > backups/chatwoot.dump
```

Esse dump não inclui anexos, Redis ou .env. Em WSL2 guarde o diretório no filesystem Linux (não em /mnt/c). Em hosts com SELinux enforcing, pode ser necessário relabel dos volumes: `:Z` para postgres/redis e `:z` para storage compartilhado. Não use chmod 777.

## 4. Diagnóstico rápido

- Acesso pela rede: confira `docker compose ps`, IP/DNS, firewall e a porta 3000. Docker Desktop/WSL2 pode precisar de encaminhamento próprio do host para a LAN; teste o endereço a partir do outro dispositivo.
- Webhook privado rejeitado: confira se `SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` está presente no .env e se Rails e Sidekiq foram recriados. Veja `docker compose logs -f sidekiq`.
- Dados parecem vazios após troca do Compose: pare a stack, não inicialize novamente e verifique se os bind mounts contêm os dados migrados.
- Não publique PostgreSQL ou Redis para integrar as aplicações; use as APIs.

As imagens são prontas, sem Dockerfile. O modelo destina-se a teste local; a configuração foi conferida contra o código da versão indicada, mas a execução integral deve ser validada no host.
