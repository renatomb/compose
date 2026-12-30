# compose

[🇺🇸English Instructions🇺🇸](README.md) | [🇧🇷Instruções em Português🇧🇷](LEIAME.md) | [🇫🇷Instructions en français🇫🇷](LISEZ-MOI.md)

Questo repository contiene molti file di configurazione da utilizzare con [Docker Compose]. Ogni file contiene una configurazione di esempio per un contenitore specifico.

## Instruzione d'uso

Installare Docker Engine o Docker Desktop con Docker Compose V2. Ogni applicazione ha una propria directory; eseguire i comandi al suo interno, non nella radice. Leggere il README dell'applicazione. Per i nuovi esempi, copiare `.env.example` in `.env` quando presente e impostare credenziali univoche.

```bash
cd <applicazione>
cp .env.example .env  # solo se presente; modificare prima di avviare
docker compose config --quiet
docker compose up -d
```

I nuovi esempi pubblicano le porte su loopback per impostazione predefinita. Per l'accesso remoto configurare una rete privata o un reverse proxy HTTPS. Verificare l'architettura dell'immagine (`docker buildx imagetools inspect IMAGE:TAG`); gli override NVIDIA richiedono driver compatibili. Supabase richiede il bootstrap; MinIO è legacy e viene compilato dal sorgente. Non salvare credenziali, backup o dati persistenti in Git. Il CI verifica la configurazione Compose, non l'avvio, la disponibilità delle immagini o la compatibilità GPU. Dependabot propone aggiornamenti settimanali dei tag supportati e delle Actions; tag mutabili e configurazioni generate esternamente richiedono revisione manuale. Fissare e testare le versioni prima della produzione.

## Contenuto della confezione

* [beszel](beszel/docker-compose.yml) — Monitoraggio leggero di host e container.
* [chatwoot](chatwoot/docker-compose.yml) un server [Chatwoot](https://www.chatwoot.com/) Community Edition.
* [chatwoot-evolution](chatwoot-evolution/README.md) — Chatwoot + Evolution API in un unico stack, con PostgreSQL e Redis condivisi.
* [cloudflare-tunnel](cloudflare-tunnel/docker-compose.yml) uno Cloudflare Tunnel utilizzando [cloudflare/cloudflared](https://hub.docker.com/r/cloudflare/cloudflared).
* [dozzle](dozzle/docker-compose.yml) — Visualizzatore dei log Docker.
* [draw.io](draw.io/docker-compose.yml) uno [draw.io](https://draw.io) server utilizzando [jgraph/draw.io](https://hub.docker.com/r/jgraph/drawio).
* [evolution-api](evolution-api/docker-compose.yml) un server [Evolution API](https://github.com/evolution-foundation/evolution-api) per l'integrazione con WhatsApp.
* [gitea](gitea/docker-compose.yml) — Server Git self-hosted (rootless).
* [gotify](gotify/docker-compose.yml) — Server di notifiche push.
* [guacamole](guacamole/docker-compose.yml) uno [Apache Guacamole](https://guacamole.apache.org/) server utilizzando [guacamole/guacamole](https://hub.docker.com/r/guacamole/guacamole).
* [homepage](homepage/docker-compose.yml) uno [Homepage](https://gethomepage.dev/latest/) server utilizzando [ghcr.io/gethomepage/homepage](https://ghcr.io/gethomepage/homepage).
* [kimai](kimai/docker-compose.yml) uno [Kimai](https://www.kimai.org/) server utilizzando [kimai/kimai2](https://hub.docker.com/r/kimai/kimai2).
* [kiwix-serve](kiwix-serve/docker-compose.yml) uno [Kiwix](https://wiki.kiwix.org/wiki/Kiwix-serve) server utilizzando [kiwix/kiwix-serve](https://github.com/kiwix/kiwix-tools/pkgs/container/kiwix-serve).
* [meshcentral](meshcentral/docker-compose.yml) — Gestione remota dei computer.
* [MeTube](metube/docker-compose.yml) uno [MeTube - YouTube downloader (web UI)](https://github.com/alexta69/metube).
* [minio](minio/docker-compose.yml) — Storage a oggetti S3 legacy (solo laboratorio; progetto archiviato).
* [mongodb](mongodb/docker-compose.yml) uno [MongoDB](https://www.mongodb.com/) server utilizzando [mongo](https://hub.docker.com/_/mongo) e [mongo-express](https://hub.docker.com/_/mongo-express).
* [mysql-phpmyadmin](mysql-phpmyadmin/docker-compose.yml) uno [MySQL](https://www.mysql.com/) server e [phpMyAdmin](https://www.phpmyadmin.net/) utilizzando [mariadb](https://hub.docker.com/_/mariadb) e [phpmyadmin](https://hub.docker.com/_/phpmyadmin).
* [myst](myst/docker-compose.yml) uno [Mysterium Network](https://www.mysterium.network/) server utilizzando [mysteriumnetwork/myst](https://hub.docker.com/r/mysteriumnetwork/myst).
* [n8n](n8n/docker-compose.yml) uno [n8n](https://n8n.io/) server utilizzando [n8nio/n8n](https://hub.docker.com/r/n8nio/n8n).
* [neko](neko/docker-compose.yml) — Browser condiviso self-hosted.
* [nextcloud](nextcloud/docker-compose.yml) uno [Nextcloud](https://nextcloud.com/) server utilizzando [nextcloud](https://hub.docker.com/_/nextcloud).
* [nginx-proxy-manager](nginx-proxy-manager/docker-compose.yml) uno [Nginx Proxy Manager](https://nginxproxymanager.com/) server utilizzando [jc21/nginx-proxy-manager](https://hub.docker.com/r/jc21/nginx-proxy-manager).
* [ntfy](ntfy/docker-compose.yml) — Notifiche push via HTTP.
* [ollama](ollama/docker-compose.yml) — Server LLM locale (GPU NVIDIA opzionale).
* [open-webui](open-webui/docker-compose.yml) — Interfaccia web per modelli locali.
* [`openvpn-server`](openvpn-server/docker-compose.yml) uno [OpenVPN] server utilizzando [kylemanna/openvpn].
* [paperless-ngx](paperless-ngx/docker-compose.yml) — Gestione documentale con OCR.
* [portainer](portainer/docker-compose.yml) uno [Portainer](https://www.portainer.io/) server utilizzando [portainer/portainer-ce](https://hub.docker.com/r/portainer/portainer-ce).
* [postgresql-pgadmin](postgresql-pgadmin/docker-compose.yml) — PostgreSQL con amministrazione web pgAdmin.
* [proxy-telegram-mtproto](proxy-telegram-mtproto/docker-compose.yml) uno [Telegram MTProto Proxy](https://github.com/TelegramMessenger/MTProxy) utilizzando [telegrammessenger/proxy](https://hub.docker.com/r/telegrammessenger/proxy).
* [rustdesk-server](rustdesk-server/docker-compose.yml) uno [RustDesk](https://rustdesk.com/) server utilizzando [rustdesk/rustdesk](https://hub.docker.com/r/rustdesk/rustdesk-server).
* [`rutorrent-client`](rutorrent-client/docker-compose.yml) uno client torrent con un'interfaccia web utilizzando [bishof/torrent].
* [seafile](seafile/docker-compose.yml) uno [Seafile](https://www.seafile.com/en/home/) server utilizzando [seafileltd/seafile](https://hub.docker.com/r/seafileltd/seafile).
* [stirling-pdf](stirling-pdf/docker-compose.yml) uno [Stirling PDF](https://stirlingtools.com/) server utilizzando [frooodle/s-pdf](https://hub.docker.com/r/frooodle/s-pdf).
* [supabase](supabase/docker-compose.yml) — Supabase self-hosted con configurazione upstream versionata.
* [traccar](traccar/README.md) uno [Traccar](https://www.traccar.org/) server utilizzando [traccar/traccar](https://hub.docker.com/r/traccar/traccar).
* [`unifi`](unifi/docker-compose.yml) uno Ubiquiti Unifi controller per gestione UAP utilizzando [jacobalberty/unifi].
* [uptime-kuma](uptime-kuma/docker-compose.yml) uno [Uptime Kuma](https://uptime.kuma.pet/) server utilizzando [soywiz/uptime-kuma](https://hub.docker.com/r/louislam/uptime-kuma).
* [vaultwarden](vaultwarden/docker-compose.yml) — Gestore di password compatibile con Bitwarden.
* [whisper-api](whisper-api/docker-compose.yml) un'API locale di trascrizione [Speaches](https://github.com/speaches-ai/speaches) con NVIDIA CUDA.

[Docker Compose]: https://docs.docker.com/compose/
[OpenVPN]: https://openvpn.net/
[bishof/torrent]: https://hub.docker.com/r/bishof/torrent
[jacobalberty/unifi]: https://hub.docker.com/r/jacobalberty/unifi
[kylemanna/openvpn]: https://hub.docker.com/r/kylemanna/openvpn
