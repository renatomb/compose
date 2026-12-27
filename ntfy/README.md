# ntfy

Adapted from Renato's working model: UID/GID, timezone, bind mounts, port 8002 and health check. [Configuration documentation](https://ntfy.sh/docs/config/).

Copy .env.example to .env and adjust UID/GID for the target host. Create directories and copy config before starting:

```sh
mkdir -p cache etc
cp etc/server.yml.example etc/server.yml
sudo chown -R 1001:1001 cache etc
docker compose up -d
docker compose exec ntfy ntfy user add --role=admin admin
```

Use your selected UID/GID in chown. Open http://localhost:8002 and authenticate. Anonymous access is denied by default; create a dedicated publisher and grant topic-specific permission with `ntfy access`. Set base-url to the real HTTPS URL and behind-proxy to true only behind a trusted proxy.

Nginx Proxy Manager (optional): attach to an existing `nginx_default` using `docker compose -f docker-compose.yml -f docker-compose.proxy.yml up -d`. Forward to ntfy:80; update the external network name if needed. Remove the host port if it is unnecessary. Back up cache and etc privately.
