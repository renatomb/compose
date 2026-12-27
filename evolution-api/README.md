# Evolution API

Standalone WhatsApp integration lab using [Evolution API](https://github.com/evolution-foundation/evolution-api), PostgreSQL and Redis. No external provider is configured.

## Setup

Copy `.env.example` to `.env`. Replace every CHANGE_ME with strong random values (use a hex password for PostgreSQL and repeat it in DATABASE_CONNECTION_URI). Use a different value for AUTHENTICATION_API_KEY. Never commit credentials.

```sh
docker compose config --quiet
docker compose up -d
docker compose logs -f api
```

Check the API at http://localhost:8080/ and list instances:

```sh
curl -H "apikey: YOUR_API_KEY" http://localhost:8080/instance/fetchInstances
```

Use the upstream API documentation to create a WHATSAPP-BAILEYS instance and pair a test number. The separate Evolution Manager frontend is not included in this minimal stack.

## Integration

Chatwoot support is enabled but no account, token or webhook is configured. The stacks have separate networks. For Docker Desktop testing, containers can reach host-published services via host.docker.internal if the host binding permits it. Alternatively attach only the application containers to a dedicated shared Docker network and use service aliases; keep database and Redis private. Configure reachable callback URLs in both directions before enabling the integration. Do not use localhost as the address of a different container. Historical import is not configured.

API is bound to loopback; PostgreSQL and Redis have no published ports. Redis is unauthenticated on the private stack network only. Back up the database and instances volume securely. Never run down -v unless intentionally deleting data. Pin a tested image version before production; latest is a mutable lab default.

See https://doc.evolution-api.com/ for API documentation. This example has not been runtime-tested.
