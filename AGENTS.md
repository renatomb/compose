# Repository instructions

This repository is a public collection of independent Docker Compose examples.

- Keep changes limited to the requested application or maintenance task. Do not change unrelated running-stack behavior or silently migrate persistent data.
- Each new application gets its own lowercase directory, docker-compose.yml, README.md and .env.example when configuration is required. Document prerequisite directories, secrets, ports, health checks, first-run commands, persistence and backup/restore. Describe optional GPU/proxy overrides separately.
- Keep README.md (English), LEIAME.md (Portuguese), LEGGIMI.md (Italian), and LISEZ-MOI.md (French) indexes synchronized and alphabetical.
- Use supported upstream images and documented variables. Prefer explicit version tags, verify registry availability and architecture (amd64/arm64) before claiming support, and note untested or archived dependencies. Avoid automatic major database upgrades; review release notes and migration procedures. Do not claim runtime tests that were not run.
- Never commit real .env files, tokens, certificates, customer identifiers, messages, database dumps or volume data. Use placeholders and .gitignore. Do not insert default production credentials, print secrets in CI or publish database/cache ports unnecessarily.
- Bind administrative interfaces to loopback by default. External access must be intentional, authenticated and protected with HTTPS or VPN. Treat Docker socket access as privileged, even with :ro; document the risk. Prefer least privilege and avoid privileged containers.
- Keep networks and persistent volumes project-scoped unless explicitly using a documented external network. Never use down -v or delete user data merely to test a configuration.
- Run docker compose config --quiet (with sample-only CI values) for changed examples and applicable overrides; use upstream prerequisites for Supabase. Workflows must use minimal permissions and must not start services or deploy automatically. Maintain .github/dependabot.yml when adding or removing application directories. Review bot PRs; no automerge by default.
- Record validation limitations in the PR or final report. When acting through Renato's agent account, use renatoagents; do not switch identities without authorization.
