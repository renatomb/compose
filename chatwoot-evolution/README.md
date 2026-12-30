# Chatwoot + Evolution API

Laboratório integrado para WhatsApp: Chatwoot Community Edition, Evolution API, um PostgreSQL com pgvector e um Redis. Imagens oficiais com versões fixadas no Compose. Sem proxy reverso, domínio público ou Dockerfile.

## 1. Instalação

Requisitos: Docker Engine ou Docker Desktop em modo Linux, Docker Compose v2 recente, Bash e OpenSSL (Linux, macOS ou WSL). Tenha preferencialmente pelo menos 8 GB de RAM disponíveis para a stack; o consumo real depende da carga. O IP ou nome DNS privado escolhido deve ser alcançável tanto pelo navegador como pelos containers.

Na pasta `chatwoot-evolution`, execute:

```bash
bash setup.sh 192.168.1.50
docker compose config --quiet
docker compose up -d
```

Substitua `192.168.1.50` pelo IP real do host Docker na LAN/VPN ou pelo seu nome DNS privado. O script apenas cria o `.env` com senhas e chaves aleatórias, sem sobrescrever um arquivo existente. Todas as opções necessárias à instalação ficam nas primeiras linhas desse arquivo. Você pode editá-lo antes de subir os containers. Alternativamente, copie `.env.example` para `.env` e substitua o host e todos os valores `CHANGE_ME` por segredos hexadecimais aleatórios (a chave do Rails deve ter 128 caracteres hexadecimais; demais segredos, 64). Não use `localhost` para as URLs deste modelo integrado.

Não é preciso criar bancos, volumes ou executar comandos Rails manualmente. No primeiro boot, o PostgreSQL cria os dois bancos; depois o serviço temporário `chatwoot-init` executa a preparação oficial do Chatwoot. Rails, Sidekiq e Evolution aguardam essa preparação. A Evolution executa suas próprias migrações na inicialização. A preparação também é segura para reinicializar com as mesmas versões.

```bash
docker compose ps -a
docker compose logs -f chatwoot-init chatwoot evolution
```

A primeira inicialização pode demorar. `chatwoot-init` deve terminar com código 0 (isso é normal); `postgres` e `redis` devem estar saudáveis, e `chatwoot`, `sidekiq` e `evolution` em execução. Se a preparação falhar, consulte `docker compose logs chatwoot-init`. Não apague os diretórios de dados para resolver um erro.

### Endereços

| Serviço | Acesso no navegador (exemplo) | Endereço dentro do Compose |
|---|---|---|
| Chatwoot | http://192.168.1.50:3000 | `http://chatwoot:3000` |
| Evolution Manager | http://192.168.1.50:8080/manager | `http://evolution:8080` |
| PostgreSQL | Não publicado | `postgres:5432` |
| Redis | Não publicado | `redis:6379` |

As portas 3000 e 8080 são publicadas nas interfaces do host, sem restrição de loopback. Use firewall e uma LAN/VPN confiável; não abra as portas para a Internet. Se já estiver usando essas portas, edite `CHATWOOT_PORT` e/ou `EVOLUTION_PORT` no `.env`. As URLs derivadas acompanharão a alteração; os endereços internos permanecem iguais.

## 2. Primeiro acesso e integração

1. Abra a URL do Chatwoot e complete o cadastro inicial do administrador. Na página de perfil, copie o **Access Token** do usuário. Obtenha o **Account ID** na URL da conta (o número após `/app/accounts/`, normalmente 1 na primeira conta).
2. Abra `EVOLUTION_URL/manager` (substitua pela URL configurada, por exemplo `http://192.168.1.50:8080/manager`). A versão 2.4.0 exige ativação de licença, inclusive para Community: se solicitado, siga o registro do Manager em `/manager/login`. A ativação requer comunicação de saída com o serviço de licenciamento da Evolution; não exige expor seu host. A **Global API Key** é o valor de `EVOLUTION_API_KEY` já gerado no `.env`; é distinta da licença obtida pelo processo de ativação. Não é necessário Postman. Até a ativação, rotas de negócio retornam HTTP 503. Consulte os [detalhes oficiais da versão](https://github.com/evolution-foundation/evolution-api/releases/tag/2.4.0) se a ativação falhar.
3. No Manager, crie uma instância WhatsApp com o nome `whatsapp-lab`, integração `WHATSAPP-BAILEYS` e faça o pareamento pelo QR Code com seu número de teste. Não use o número de produção no primeiro teste.
4. Antes de configurar a integração na Evolution, no Chatwoot vá a **Settings → Inboxes → Add Inbox → API**, crie uma caixa com nome `WhatsApp Lab` e use o webhook **`http://evolution:8080/chatwoot/webhook/whatsapp-lab`**. Adicione seu usuário como agente da caixa.
5. No Manager, na instância `whatsapp-lab`, abra a integração Chatwoot (Integrations → Chatwoot). Habilite-a e configure:

   | Campo | Valor |
   |---|---|
   | URL | `http://chatwoot:3000` |
   | Account ID | ID obtido no passo 1 |
   | Token | Access Token obtido no passo 1 |
   | Inbox name / Name Inbox | `WhatsApp Lab` (exatamente o nome criado no passo 4) |
   | Auto Create | Ativado (a Evolution reutiliza a caixa existente pelo nome) |
   | Reopen Conversation | Ativado |
   | Sign messages | Desativado |
   | Conversation Pending | Desativado |
   | Import contacts / Import messages | Desativados para o primeiro teste |

   Salve a configuração. O nome depois de `/webhook/` deve ser o nome da instância Evolution (não o da caixa Chatwoot). A caixa pré-criada garante que o callback permaneça interno mesmo se o Manager exibir um webhook baseado na URL externa. O token e o ID do Chatwoot são gerados pelo próprio Chatwoot; não são chaves que possam ser geradas antecipadamente no Compose.

6. Envie uma mensagem de outro número para o WhatsApp de teste. Confirme o recebimento no Chatwoot, responda pela caixa e confirme o retorno no WhatsApp. Teste também um áudio/anexo nos dois sentidos.

Se preferir configurar a integração por API em vez do Manager, o endpoint é `POST /chatwoot/set/whatsapp-lab` na Evolution, autenticado pelo cabeçalho `apikey` com `EVOLUTION_API_KEY`. O Manager é suficiente para o piloto.

### Se houver erro de conexão

- **Hostname 'localhost' has no public ip addresses**: confira se a caixa API está usando o webhook interno acima e se `LAB_HOST` é um IP/DNS real, não localhost. `SAFE_FETCH_ALLOW_PRIVATE_NETWORK=true` e `OUTBOUND_ALLOW_PRIVATE_NETWORK=true` são necessários neste laboratório para permitir destinos privados. Se alterou `.env`, execute `docker compose up -d` para aplicar.
- O Chatwoot usa sua URL configurada para gerar links de mídia. A Evolution precisa conseguir alcançar essa URL; um DNS que funciona apenas no navegador ou um endereço de loopback não serve. Teste a partir do container, substituindo pelo seu endereço: `docker compose exec evolution node -e "fetch('http://192.168.1.50:3000').then(r=>console.log(r.status)).catch(console.error)"`.
- Se a Evolution não conseguir chamar o Chatwoot, confirme a URL interna no Manager, token e Account ID. Se o fluxo inverso falhar, verifique a URL da caixa API e se o nome da instância corresponde ao webhook. Consulte `docker compose logs -f chatwoot sidekiq evolution`.
- HTTP 503 com `LICENSE_REQUIRED`: complete a ativação da Evolution; não troque aleatoriamente a chave global.

## 3. Persistência, backup e restauração

Todos os dados persistentes ficam na pasta desta stack, por bind mounts relativos:

| Diretório | Conteúdo |
|---|---|
| `./postgres/` | PostgreSQL 16: bancos `chatwoot` e `evolution_db` |
| `./redis/` | Redis (AOF/RDB) |
| `./storage/` | Anexos e uploads do Chatwoot |
| `./instances/` | Arquivos de instâncias da Evolution |
| `.env` | Segredos e configuração (guardar junto ao backup, com acesso restrito) |

Os diretórios são criados automaticamente pelo Docker. Para backup consistente em laboratório, pare a stack com `docker compose down` (não use `-v`), copie a pasta completa para seu destino de backup preservando permissões, donos numéricos e arquivos ocultos, e volte a subir com `docker compose up -d`. Por exemplo, em Linux:

```bash
docker compose down
sudo rsync -aH --numeric-ids ./ /caminho/do/backup/chatwoot-evolution/
docker compose up -d
```

Para restaurar, copie o backup completo para uma pasta vazia, preserve as permissões, mantenha as versões das imagens e execute `docker compose up -d`. Ajuste o host/URLs se necessário. Não regenere as senhas de uma base já inicializada. A licença pode exigir reativação conforme as regras da Evolution.

## 4. Arquitetura e uso com proxy (opcional)

- PostgreSQL compartilhado com bancos e usuários distintos; a extensão pgvector fica disponível para o Chatwoot. A Evolution usa a credencial do Chatwoot (reaproveitada automaticamente) pela URI de integração nativa para recursos como etiquetas, status e importação opcional. Assim, a Evolution é um componente confiável com acesso ao banco do Chatwoot; não há isolamento de segurança entre as aplicações.
- Redis compartilhado com senha única, base lógica 0 para Chatwoot/Sidekiq e 6 para Evolution. Isso evita colisões, mas não isola memória nem falhas. Não execute `FLUSHALL`.
- O script de inicialização dos bancos só é executado pelo PostgreSQL em um diretório de dados vazio. As senhas no `.env` precisam corresponder às já gravadas no banco.
- O Compose publica somente as portas HTTP das aplicações. Se optar por proxy reverso posteriormente, sobrescreva `CHATWOOT_URL` e `EVOLUTION_URL` no topo do `.env` com as URLs do proxy, use `FORCE_SSL=true` quando houver HTTPS e configure o encaminhamento de WebSocket e os cabeçalhos de proxy. As URLs internas entre containers e o webhook não precisam mudar.
- O acesso a destinos privados está deliberadamente habilitado para o laboratório; isso relaxa a proteção contra SSRF. Não publique a stack para usuários não confiáveis com essas opções. Reavalie a segurança antes de qualquer implantação pública.

Referências: [Chatwoot Docker](https://developers.chatwoot.com/self-hosted/deployment/docker), [Evolution API 2.4.0](https://github.com/evolution-foundation/evolution-api/releases/tag/2.4.0), [pgvector](https://github.com/pgvector/pgvector).

**Estado de validação:** modelo inicial baseado nas versões fixadas e respectivos códigos/documentação. A validação de configuração pelo CI não substitui um teste de execução e integração real com WhatsApp.
