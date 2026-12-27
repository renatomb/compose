# UniFi Network Controller

## Visão geral
Provisiona o controlador UniFi (imagem `jacobalberty/unifi`) para gerenciar access points, switches e roteadores da Ubiquiti.

## Pré-requisitos
- Docker 20.10+ com plugin Docker Compose v2.
- Portas TCP/UDP necessárias liberadas no firewall e roteadas para o host.
- Volume `./unifi` com espaço para banco MongoDB embutido e configurações.

## Como usar
1. Ajuste as portas mapeadas caso alguma conflite com serviços locais (leia a documentação da Ubiquiti para portas requeridas).
2. Defina o timezone correto em `TZ` (ex.: `America/Sao_Paulo`).
3. Suba com `docker compose up -d`.
4. Acesse `https://localhost:8443` para finalizar o assistente.

## Configuração
- **Imagem**: `jacobalberty/unifi:stable`.
- **Portas expostas**:
  - `8080/tcp`: portal inform/adopt.
  - `8443/tcp`: interface web.
  - `6789/tcp`: teste de throughput pelo app móvel UniFi (opcional).
  - `3478/udp`: STUN.
  - `10001/udp`: descoberta de dispositivos.
- **Volume**: `./unifi:/unifi` guarda banco de dados e backups.
- **Variáveis**: `TZ` define o fuso horário; adicione outras conforme necessidades (ex.: `UNIFI_HTTP_PORT`).

## Teste de throughput
- A porta `6789/tcp` foi mapeada para permitir o teste móvel, conforme a [referência de portas da Ubiquiti](https://help.ui.com/hc/en-us/articles/218506997-Required-Ports-Reference) e o [Compose da imagem](https://github.com/jacobalberty/unifi-docker/blob/main/docker-compose.yml).
- Se o recurso não for utilizado, remova o mapeamento. Para utilizá-lo apenas na LAN, restrinja a publicação ao IP LAN do host, por exemplo, `192.168.1.10:6789:6789/tcp` (substitua pelo IP real) e aplique regras de firewall compatíveis com portas publicadas pelo Docker. Não encaminhe essa porta na WAN.
- Valide com `docker compose config --quiet`, recrie o serviço com `docker compose up -d` e confirme o mapeamento com `docker compose port unifi 6789`. Teste a partir de um dispositivo móvel na LAN, com uma versão do controlador que ofereça o recurso.

## Manutenção
- Faça backup regular do diretório `./unifi`.
- Antes de atualizar, execute `docker compose pull` seguido de `docker compose up -d`.
- Monitore com `docker compose logs -f unifi`.

---
Autor: Renato Monteiro Batista
