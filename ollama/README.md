# Ollama

Local model server. [Upstream Docker documentation](https://docs.ollama.com/docker).

Create the private shared network once (`docker network create ai-local`); skip this if it already exists. Copy `.env.example` to `.env` if custom ports are needed.

CPU: `docker compose up -d`.

NVIDIA GPU: `docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d`. Requires NVIDIA Container Toolkit on Linux or Docker Desktop with WSL2 and compatible Windows driver. Confirm GPU access first. Run `docker compose exec ollama ollama pull qwen2.5:3b` and `curl http://localhost:11434/api/tags`.

Open WebUI can connect to `http://ollama:11434` via ai-local. Ollama has no authentication by default; never expose its API publicly. Models persist in the models volume. GPU memory is shared with other AI services; load smaller models first.
