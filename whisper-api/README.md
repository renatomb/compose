# Whisper API (Speaches)

Local OpenAI-compatible speech-to-text API using [Speaches](https://github.com/speaches-ai/speaches) and faster-whisper. NVIDIA CUDA acceleration; no paid transcription API required.

## Setup

Use Docker Desktop with WSL2 and a compatible NVIDIA Windows driver, or Linux Docker with NVIDIA Container Toolkit. Verify GPU access first. Copy .env.example to .env and replace WHISPER_API_KEY with a strong random secret.

```sh
docker compose config --quiet
docker compose up -d
docker compose logs -f
curl http://localhost:8000/health
```

## Transcription

Example using a multilingual model and Portuguese audio (shell syntax):

```sh
curl http://localhost:8000/v1/audio/transcriptions \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -F "file=@audio.ogg" \
  -F "model=Systran/faster-whisper-small" \
  -F "language=pt" \
  -F "response_format=json"
```

The first model use may require a download from Hugging Face. If the installed version requires explicit model installation, use its model management API documented at http://localhost:8000/docs. The cache is persistent; idle models are unloaded after 300 seconds by default. Start with small and evaluate medium or large-v3 for accuracy and GPU memory.

For n8n use an HTTP Request node with multipart form data and bearer authentication. The API binds to loopback by default; for another container use a dedicated shared Docker network or a deliberately configured host endpoint. Keep access private and avoid logging customer audio or tokens.

The CUDA image tag follows the upstream Compose example and is mutable. Pin a tested release or digest before production. See https://speaches.ai/ for documentation. Runtime and GPU validation remain pending.
