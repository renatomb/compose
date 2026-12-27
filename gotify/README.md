# Gotify

[Gotify](https://gotify.net/docs/install) push notification server with SQLite storage. Copy .env.example to .env, set a strong initial password, and run `docker compose up -d`. Visit http://localhost:8081 and create an application with its own token. Environment credentials apply to the initial database only; rotate existing passwords in the interface. Back up /app/data. Use HTTPS for non-local clients.
