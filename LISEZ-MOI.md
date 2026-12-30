# compose

[🇺🇸English Instructions🇺🇸](README.md) | [🇧🇷Instruções em Português🇧🇷](LEIAME.md) | [🇮🇹Instruzione Italiane🇮🇹](LEGGIMI.md)

Ce référentiel contient de nombreux fichiers de configuration à utiliser avec [Docker Compose]. Chaque fichier contient un exemple de configuration pour un conteneur Docker.

## Instructions d'utilisation

Installer Docker Engine ou Docker Desktop avec Docker Compose V2. Chaque application possède son propre répertoire ; exécuter les commandes dans ce répertoire, pas à la racine. Lire le README de l'application. Pour les nouveaux exemples, copier `.env.example` vers `.env` s'il existe et définir des identifiants uniques.

```bash
cd <application>
cp .env.example .env  # seulement si présent ; modifier avant le démarrage
docker compose config --quiet
docker compose up -d
```

Les nouveaux exemples publient les ports sur loopback par défaut. Pour l'accès à distance, configurer un réseau privé ou un proxy inverse HTTPS. Vérifier l'architecture de l'image (`docker buildx imagetools inspect IMAGE:TAG`) ; les overrides NVIDIA exigent des pilotes compatibles. Supabase nécessite un bootstrap ; MinIO est historique et compilé depuis le code source. Ne jamais versionner les identifiants, sauvegardes ou données persistantes. Le CI valide la configuration Compose, pas le démarrage, la disponibilité des images ni la compatibilité GPU. Dependabot propose des mises à jour hebdomadaires des tags compatibles et des Actions ; les tags mutables et les configurations générées en externe nécessitent une revue manuelle. Épingler et tester les versions avant la production.

## Contenu du colis

* [beszel](beszel/docker-compose.yml) — Surveillance légère des hôtes et conteneurs.
* [chatwoot](chatwoot/docker-compose.yml) un serveur [Chatwoot](https://www.chatwoot.com/) Community Edition.
* [chatwoot-evolution](chatwoot-evolution/README.md) — Chatwoot + Evolution API dans une seule stack, avec PostgreSQL et Redis partagés.
* [cloudflare-tunnel](cloudflare-tunnel/docker-compose.yml) un Cloudflare Tunnel en utilisant [cloudflare/cloudflared](https://hub.docker.com/r/cloudflare/cloudflared).
* [dozzle](dozzle/docker-compose.yml) — Visionneuse de journaux Docker.
* [draw.io](draw.io/docker-compose.yml) un [draw.io](https://draw.io) serveur en utilisant [jgraph/draw.io](https://hub.docker.com/r/jgraph/drawio).
* [evolution-api](evolution-api/docker-compose.yml) un serveur [Evolution API](https://github.com/evolution-foundation/evolution-api) pour l'intégration WhatsApp.
* [gitea](gitea/docker-compose.yml) — Serveur Git auto-hébergé (rootless).
* [gotify](gotify/docker-compose.yml) — Serveur de notifications push.
* [guacamole](guacamole/docker-compose.yml) un [Apache Guacamole](https://guacamole.apache.org/) serveur en utilisant [guacamole/guacamole](https://hub.docker.com/r/guacamole/guacamole).
* [homepage](homepage/docker-compose.yml) un [Homepage](https://gethomepage.dev/latest/) server en utilisant [ghcr.io/gethomepage/homepage](https://ghcr.io/gethomepage/homepage).
* [kimai](kimai/docker-compose.yml) un [Kimai](https://www.kimai.org/) serveur en utilisant [kimai/kimai2](https://hub.docker.com/r/kimai/kimai2).
* [kiwix-serve](kiwix-serve/docker-compose.yml) un [Kiwix](https://wiki.kiwix.org/wiki/Kiwix-serve) serveur en utilisant [kiwix/kiwix-serve](https://github.com/kiwix/kiwix-tools/pkgs/container/kiwix-serve).
* [meshcentral](meshcentral/docker-compose.yml) — Gestion à distance des ordinateurs.
* [MeTube](metube/docker-compose.yml) un [MeTube - YouTube downloader (web UI)](https://github.com/alexta69/metube).
* [minio](minio/docker-compose.yml) — Stockage objet S3 historique (laboratoire uniquement ; projet archivé).
* [mongodb](mongodb/docker-compose.yml) un [MongoDB](https://www.mongodb.com/) serveur en utilisant [mongo](https://hub.docker.com/_/mongo) et [mongo-express](https://hub.docker.com/_/mongo-express).
* [mysql-phpmyadmin](mysql-phpmyadmin/docker-compose.yml) un [MySQL](https://www.mysql.com/) serveur et [phpMyAdmin](https://www.phpmyadmin.net/) en utilisant [mariadb](https://hub.docker.com/_/mariadb) et [phpmyadmin](https://hub.docker.com/_/phpmyadmin).
* [myst](myst/docker-compose.yml) un [Mysterium Network](https://www.mysterium.network/) serveur en utilisant [mysteriumnetwork/myst](https://hub.docker.com/r/mysteriumnetwork/myst).
* [n8n](n8n/docker-compose.yml) un [n8n](https://n8n.io/) serveur en utilisant [n8nio/n8n](https://hub.docker.com/r/n8nio/n8n).
* [neko](neko/docker-compose.yml) — Navigateur partagé auto-hébergé.
* [nextcloud](nextcloud/docker-compose.yml) un [Nextcloud](https://nextcloud.com/) serveur en utilisant [nextcloud](https://hub.docker.com/_/nextcloud).
* [nginx-proxy-manager](nginx-proxy-manager/docker-compose.yml) un [Nginx Proxy Manager](https://nginxproxymanager.com/) serveur en utilisant [jc21/nginx-proxy-manager](https://hub.docker.com/r/jc21/nginx-proxy-manager).
* [ntfy](ntfy/docker-compose.yml) — Notifications push via HTTP.
* [ollama](ollama/docker-compose.yml) — Serveur LLM local (GPU NVIDIA facultatif).
* [open-webui](open-webui/docker-compose.yml) — Interface web pour modèles locaux.
* [`openvpn-server`](openvpn-server/docker-compose.yml) un [OpenVPN] serveur en utilisant [kylemanna/openvpn].
* [paperless-ngx](paperless-ngx/docker-compose.yml) — Gestion documentaire avec OCR.
* [portainer](portainer/docker-compose.yml) un [Portainer](https://www.portainer.io/) serveur en utilisant [portainer/portainer-ce](https://hub.docker.com/r/portainer/portainer-ce).
* [postgresql-pgadmin](postgresql-pgadmin/docker-compose.yml) — PostgreSQL avec administration web pgAdmin.
* [proxy-telegram-mtproto](proxy-telegram-mtproto/docker-compose.yml) un [Telegram MTProto Proxy](https://github.com/TelegramMessenger/MTProxy) en utilisant [telegrammessenger/proxy](https://hub.docker.com/r/telegrammessenger/proxy).
* [rustdesk-server](rustdesk-server/docker-compose.yml) un [RustDesk](https://rustdesk.com/) serveur en utilisant [rustdesk/rustdesk](https://hub.docker.com/r/rustdesk/rustdesk-server).
* [`rutorrent-client`](rutorrent-client/docker-compose.yml) un client torrent avec une interface web en utilisant [bishof/torrent].
* [seafile](seafile/docker-compose.yml) un [Seafile](https://www.seafile.com/en/home/) serveur en utilisant [seafileltd/seafile](https://hub.docker.com/r/seafileltd/seafile).
* [stirling-pdf](stirling-pdf/docker-compose.yml) un [Stirling PDF](https://stirlingtools.com/) serveur en utilisant [frooodle/s-pdf](https://hub.docker.com/r/frooodle/s-pdf).
* [supabase](supabase/docker-compose.yml) — Supabase auto-hébergé avec configuration upstream versionnée.
* [traccar](traccar/README.md) un [Traccar](https://www.traccar.org/) serveur en utilisant [traccar/traccar](https://hub.docker.com/r/traccar/traccar).
* [`unifi`](unifi/docker-compose.yml) un Ubiquiti Unifi contrôleur pour la gestion UAP en utilisant [jacobalberty/unifi].
* [uptime-kuma](uptime-kuma/docker-compose.yml) un [Uptime Kuma](https://uptime.kuma.pet/) serveur en utilisant [soywiz/uptime-kuma](https://hub.docker.com/r/louislam/uptime-kuma).
* [vaultwarden](vaultwarden/docker-compose.yml) — Coffre de mots de passe compatible Bitwarden.
* [whisper-api](whisper-api/docker-compose.yml) une API locale de transcription [Speaches](https://github.com/speaches-ai/speaches) avec NVIDIA CUDA.


[Docker Compose]: https://docs.docker.com/compose/
[OpenVPN]: https://openvpn.net/
[bishof/torrent]: https://hub.docker.com/r/bishof/torrent
[jacobalberty/unifi]: https://hub.docker.com/r/jacobalberty/unifi
[kylemanna/openvpn]: https://hub.docker.com/r/kylemanna/openvpn

