# Evolution API — laboratório self-hosted

Evolution API v2.4.0, Manager integrado, PostgreSQL 15 e Redis. Roda diretamente na porta 8080, sem proxy reverso ou frontend adicional. É independente do Chatwoot; pode ser configurada sozinha ou integrada a ele.

## 1. Instalação nova

Requer Docker Engine/Desktop, Compose V2 e Bash com OpenSSL (Linux/WSL2). Dentro deste diretório:

```bash
# Gera as duas credenciais sem sobrescrever um .env existente.
if [ ! -e .env ]; then
  (
    set -eu
    umask 077
    key=$(openssl rand -hex 24)
    pg=$(openssl rand -hex 24)
    sed -e "s/^AUTHENTICATION_API_KEY=.*/AUTHENTICATION_API_KEY=$key/" \
        -e "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$pg/" .env.example > .env
  )
fi
mkdir -p instances postgres redis
```

A URI do PostgreSQL é montada pelo Compose usando a mesma `POSTGRES_PASSWORD`; use a senha hexadecimal gerada (não é necessário URL encoding). A `AUTHENTICATION_API_KEY` é sua chave global de acesso à API/Manager, diferente da senha do banco. Guarde ambas.

### Endereço

Para teste isolado no próprio host, `SERVER_URL=http://localhost:8080` é suficiente. Para acessar por LAN/VPN ou integrar com o Chatwoot, configure `SERVER_URL` **antes** de cadastrar a integração. Por exemplo, `SERVER_URL=http://192.168.1.50:8080` ou `http://evolution.lab.example:8080`, usando seu IP/DNS real. O Chatwoot precisa alcançar essa URL porque a Evolution a usa para gerar o webhook da caixa de entrada. A porta do host é `EVOLUTION_PORT`; mantenha `SERVER_PORT=8080` (porta interna). A porta da API é publicada nas interfaces do host; bancos ficam apenas na rede Docker. Use firewall e LAN/VPN confiáveis, sem NAT na internet.

`OUTBOUND_ALLOW_PRIVATE_NETWORK=true` permite URLs privadas para mídias e proxies nesta versão. É uma flexibilização global da proteção de requisições de saída; mantenha apenas no laboratório privado e com usuários confiáveis. Em ambiente não confiável, volte para `false`.

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs -f api
```

Aguarde a inicialização/migrações do banco. Saia do acompanhamento de logs com Ctrl+C (não para os containers).

## 2. Ativar a licença e conectar o WhatsApp

A partir da v2.4.0 a ativação é obrigatória; as rotas de negócios retornam HTTP 503 até concluir o registro. A licença Community possui fluxo de registro no próprio Manager.

1. Abra `http://IP-OU-DNS:8080/manager/login` no navegador (ou localhost:8080 para teste local). A chave Global API Key é o valor gerado em `AUTHENTICATION_API_KEY` no seu .env. Se a ativação ainda não foi feita, o Manager encaminha para o registro da Evolution Foundation. Complete o cadastro e retorne ao Manager pelo callback; não exige Postman nem publicar o servidor na internet. O navegador e o servidor precisam de acesso à internet para a ativação.
2. Se já possui uma chave de licença válida emitida pelo serviço, também pode configurá-la como `AUTHENTICATION_API_KEY` para ativar no boot. Não substitua uma chave que já usa sem necessidade. O registro via navegador grava a licença no PostgreSQL (tabela RuntimeConfig), enquanto a chave global do .env continua sendo a credencial de autenticação.
3. Confira o estado da licença em `http://IP-OU-DNS:8080/license/status`. Deve informar `status: active`. O campo de chave é mascarado, não é uma nova senha para copiar.
4. Abra o Manager e crie uma instância chamada `whatsapp-lab` (ou outro nome simples), integração **WhatsApp Baileys / WHATSAPP-BAILEYS**. No cartão da instância, solicite o QR Code; no WhatsApp Business do número secundário, abra Aparelhos conectados → Conectar um aparelho e escaneie. Aguarde status conectado/open.
5. Teste recebimento/envio com um contato próprio ou de teste antes de habilitar automações.

Se o registro falhar, confira a conectividade à [Evolution Foundation](https://docs.evolutionfoundation.com.br/licensing) e a URL aberta no navegador. A [release v2.4.0](https://github.com/evolution-foundation/evolution-api/releases/tag/2.4.0) e as [notas de ativação](https://github.com/evolution-foundation/evolution-api/releases/tag/2.4.0-rc1) descrevem a tela e os endpoints de licença. A ativação e os heartbeats de licenciamento são independentes de `TELEMETRY_ENABLED=false`. Baileys é uma integração não oficial; não use o número principal neste piloto.

## 3. Integrar com Chatwoot

Suba o [Chatwoot](../chatwoot/README.md) e crie a conta pelo assistente. As stacks não precisam compartilhar a rede Docker: neste cenário ambas publicam suas portas e usam endereços alcançáveis pela LAN/VPN. Nenhum proxy reverso nem domínio público é necessário.

Exemplo de duas aplicações no mesmo host, IP **ilustrativo** 192.168.1.50:

| Arquivo | Configuração |
| --- | --- |
| chatwoot/.env | `FRONTEND_URL=http://192.168.1.50:3000` |
| chatwoot/.env | `SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` |
| evolution-api/.env | `SERVER_URL=http://192.168.1.50:8080` |
| evolution-api/.env | `OUTBOUND_ALLOW_PRIVATE_NETWORK=true` |

Se estiverem em hosts distintos, use o endereço de cada host. Não confunda `localhost` do navegador com o `localhost` de um container. O endereço LAN, VPN ou DNS precisa ser alcançável **de dentro** dos dois containers:

```bash
# Dentro da pasta evolution-api (substitua o IP pelo do Chatwoot)
docker compose exec -T api node -e 'fetch(process.argv[1]).then(r=>console.log(r.status)).catch(e=>{console.error(e);process.exitCode=1})' http://192.168.1.50:3000/

# Dentro da pasta chatwoot (substitua o IP pelo da Evolution)
docker compose exec -T sidekiq ruby -rnet/http -e 'puts Net::HTTP.get_response(URI(ARGV[0])).code' http://192.168.1.50:8080/license/status
```

Uma resposta HTTP demonstra conectividade; timeout/conexão recusada indica problema de rota, firewall, DNS ou publicação de porta. Se Docker Desktop/WSL2 não alcançar um endereço da LAN ou VPN, resolva o roteamento/encaminhamento no host (ou use endereço alcançável por ambos) antes de configurar o webhook.

### Configuração no Manager

1. No Chatwoot, copie o ID numérico da conta (o trecho em `/app/accounts/1/...`, por exemplo) e o **Access Token** do seu usuário administrador em Perfil/Configurações do perfil.
2. Na instância do Manager, acesse Integrações → Chatwoot. Use o seguinte:

| Campo | Valor para o primeiro piloto |
| --- | --- |
| Enabled | Sim |
| Chatwoot URL | `http://192.168.1.50:3000` (sem sufixo /app ou /api) |
| Account ID | ID da conta (ex. 1) |
| Token | Access Token do Chatwoot, não a chave da Evolution |
| Name Inbox | WhatsApp Lab |
| Auto Create | Sim |
| Sign Messages | Não (opcional) |
| Reopen Conversation | Sim |
| Conversation Pending | Não |
| Import Contacts | Não |
| Import Messages | Não |
| Merge Brazil Contacts | Não inicialmente |

Salve. Este modelo habilita `CHATWOOT_ENABLED=true`; a Evolution cria um inbox do tipo API e configura o webhook a partir de `SERVER_URL`. O modo sem importação não exige publicar o banco PostgreSQL do Chatwoot nem repassar suas credenciais.

Confira em Configurações → Caixas de entrada no Chatwoot, abra WhatsApp Lab, confira a participação do seu agente e a URL do webhook (ex.: `http://192.168.1.50:8080/chatwoot/webhook/whatsapp-lab`). Se o inbox já existia, a Evolution pode reaproveitá-lo sem atualizar o webhook; corrija o endereço no próprio Chatwoot. Não crie outro inbox só para corrigir a URL.

Envie uma mensagem para o número secundário, abra a conversa no Chatwoot, responda e confirme que voltou ao WhatsApp. Teste um áudio/arquivo em ambos os sentidos. Para erro `Hostname '...' has no public ip addresses`, confirme que o webhook não está em localhost e que o Chatwoot tem `SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` aplicado tanto ao Rails quanto ao Sidekiq.

Se o Manager não apresentar o formulário, o endpoint da versão fixada é `POST /chatwoot/set/whatsapp-lab` com cabeçalho `apikey` da Evolution e corpo JSON:
```json
{
  "enabled": true,
  "accountId": "1",
  "token": "ACCESS_TOKEN_CHATWOOT",
  "url": "http://192.168.1.50:3000",
  "nameInbox": "WhatsApp Lab",
  "signMsg": false,
  "reopenConversation": true,
  "conversationPending": false,
  "autoCreate": true,
  "importContacts": false,
  "importMessages": false,
  "mergeBrazilContacts": false
}
```
Substitua o ID, token, URL e nome da instância. Prefira Manager; não publique tokens em logs, histórico ou Git.

## 4. Atualizar o modelo antigo (named volumes)

**Se você já subiu a Evolution, não execute a instalação nova.** Não apague volumes, não rode `down -v` e não substitua seu .env. A licença e o registro das instâncias ficam no banco, e os arquivos de sessão também precisam ser preservados. Faça backup antes de qualquer mudança.

1. Na pasta da instalação antiga, pare a stack: `docker compose down` sem `-v`.
2. Atualize os arquivos do modelo mantendo seu .env. Confirme que a versão em uso é v2.4.0 para fixar `EVOLUTION_VERSION=v2.4.0`; se for outra, não faça downgrade ou upgrade junto com a migração. Em .env, mantenha a senha original do PostgreSQL e a chave global; remova a linha antiga `DATABASE_CONNECTION_URI`, que agora é montada pelo Compose (a nova montagem pressupõe a configuração padrão do modelo: banco evolution_db, usuário evolution, serviço postgres). Ajuste `SERVER_URL` e inclua `OUTBOUND_ALLOW_PRIVATE_NETWORK=true` para o laboratório.
3. **Antes de executar up**, copie os dados com o helper de migração:

```bash
bash migrate-volumes.sh
docker compose config --quiet
docker compose up -d
docker compose ps
```

O helper copia os três volumes originais (`evolution-api_instances`, `evolution-api_postgres_data`, `evolution-api_redis_data`) com permissões e proprietários preservados, usando uma imagem auxiliar Alpine pronta, em uma etapa local. Os originais ficam intactos. Se usou outro nome de projeto Compose, passe-o como argumento: `bash migrate-volumes.sh meu-projeto`. Se algum diretório de destino já existir, mova-o para fora do caminho (sem apagar dados); o helper se recusa a sobrescrevê-lo. Verifique o estado de licença, instâncias e mensagens antes de considerar remoção dos volumes antigos. Não execute se já utiliza bind mounts.

## 5. Persistência, backup e transferência

```text
evolution-api/
├── docker-compose.yml
├── .env
├── instances/
├── postgres/
└── redis/
```

Pare a stack com `docker compose down`. Copie o diretório inteiro, incluindo .env, preservando permissões/proprietários numéricos (ex.: `sudo rsync -aH --numeric-ids ./ /caminho/backup/evolution-api/`). Reinicie com `docker compose up -d`. Na máquina de destino, mantenha as mesmas versões de imagens, restaure dados e .env e ajuste `SERVER_URL` e o webhook existente no Chatwoot se necessário. Confirme licença e sessões após restaurar. O estado da licença está no PostgreSQL; não descarte o banco. Um dump lógico complementar:

```bash
mkdir -p backups
docker compose exec -T postgres pg_dump -U evolution -d evolution_db -Fc > backups/evolution.dump
```

O dump não inclui arquivos de sessão, Redis ou .env. Mantenha backups protegidos. Em WSL2 use o filesystem Linux, não /mnt/c. Em SELinux enforcing, acrescente `:Z` aos bind mounts privados se precisar de relabel. Não use chmod 777.

Modelo com imagens prontas; configuração cotejada com o código e notas da v2.4.0. O teste funcional completo requer execução e pareamento no host.
