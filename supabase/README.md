# Supabase (self-hosted)

The complete [official Supabase Docker stack](https://supabase.com/docs/guides/self-hosting/docker), retrieved at the commit in upstream.ref. This example uses Compose include and a local override rather than maintaining a partial copy of the upstream database initialization, gateway, storage, auth, realtime, dashboard and edge runtime configuration.

## Setup

Requires Git, OpenSSL, a POSIX shell (WSL on Windows), and Docker Compose 2.24.4 or later. Upstream recommends at least 4 GB RAM / 2 CPU cores and 8 GB RAM / 4 cores for more comfortable use. Check free memory before running this together with other stacks.

```sh
sh bootstrap.sh
cd upstream
sh utils/generate-keys.sh --update-env
cd ..
```

Inspect `upstream/.env` privately and follow the [upstream security checklist](https://supabase.com/docs/guides/self-hosting/docker#configuring-and-securing-supabase). Replace **all** stock credentials and secrets, including dashboard password/user, PostgreSQL password, JWT/API keys, storage and encryption secrets. Key-generation utilities may print secrets; do not paste their output into logs or Git. Review the generated values and optional asymmetric-key setup in the upstream documentation. Set SUPABASE_PUBLIC_URL, API_EXTERNAL_URL and SITE_URL to http://localhost:8003 for the initial lab (SITE_URL may instead be your application URL). Configure mail before relying on email auth. Keep signup settings appropriate for your application.

From this directory, use explicit -f so the local port override is applied:

```sh
docker compose -f docker-compose.yml config --quiet
docker compose -f docker-compose.yml up -d
docker compose -f docker-compose.yml ps
```

Studio and API gateway: http://localhost:8003. Database pooler: localhost:5434 (session) and localhost:6543 (transaction). All published ports in this example are bound to loopback. Do not run upstream/run.sh start or start upstream/docker-compose.yml directly unless you intentionally review its port bindings. For remote use, configure HTTPS and reverse proxy and revisit all URLs, auth and RLS policies. Logs/analytics and other upstream optional overrides are not enabled by default.

The fetched upstream directory and its data are intentionally gitignored. Back up its .env securely, PostgreSQL, Storage and all relevant volumes; retain the exact upstream ref and test restoration. Update upstream.ref only after reviewing diffs, migration instructions and a backup. Bootstrap refuses to overwrite an existing directory. Dependabot cannot inspect the fetched upstream manifests from this repository; the pin requires manual review. Upstream code is Apache-2.0. See the linked official project for license and support.
