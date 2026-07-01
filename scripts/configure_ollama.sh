#!/usr/bin/env bash
set -euo pipefail
MODEL=${1:-llama3}
if ! command -v ollama >/dev/null 2>&1; then
  echo "Ollama CLI not found. Install Ollama or start Docker profile: docker compose -f infra/docker/docker-compose.yml --profile ollama up -d ollama"
  exit 1
fi
ollama pull "$MODEL"
ollama list
