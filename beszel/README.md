# Beszel

Lightweight monitoring hub and optional Linux host agent. [Agent installation](https://www.beszel.dev/guide/agent-installation).

Copy .env.example to .env. Start just the hub: `docker compose up -d beszel`; create the admin at http://localhost:8090. Use Add System, select socket connection (/beszel_socket/beszel.sock), then copy the displayed public key and token to .env. Start `docker compose --profile agent up -d`. Adjust HUB_URL if host port differs. For other hosts use the hub-generated agent configuration and a reachable protected hub URL (prefer VPN). Host network and Docker socket are Linux-oriented; Docker Desktop sees the Linux VM, not all Windows metrics. Docker socket access is privileged even with :ro; only run a trusted agent. Back up hub-data and agent-data.
