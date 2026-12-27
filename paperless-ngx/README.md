# Paperless-ngx

Document management and OCR, with PostgreSQL and Redis. [Documentation](https://docs.paperless-ngx.com/). This is a fresh-install example, not a migration from v2.

Copy .env.example to .env; generate independent random database password and application secret. Create consume directory (`mkdir -p consume`) and ensure it is writable by the container. Run `docker compose up -d`, then `docker compose exec webserver createsuperuser`. Open http://localhost:8010. Add test PDFs to consume. Portuguese OCR is configured; adjust languages as needed. Office documents requiring Tika/Gotenberg are not configured. Back up database, data, media and configuration; use the upstream document exporter as an additional backup. Use HTTPS for remote access.
