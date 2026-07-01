#!/usr/bin/env bash
set -euo pipefail
PROVIDER="${1:-codex}"
MODEL="${2:-llama3}"
echo '== Step 1: Start Docker enterprise stack =='
docker compose -f infra/docker/docker-compose.yml up -d redis postgres qdrant minio || echo 'Docker stack did not start. Check Docker Desktop is running.'
if [ "$PROVIDER" = "ollama" ]; then
  echo '== Step 2: Start/check Ollama =='
  if command -v ollama >/dev/null 2>&1; then
    ollama pull "$MODEL"
    (ollama serve >/tmp/ollama.log 2>&1 & ) || true
  else
    docker compose -f infra/docker/docker-compose.yml --profile ollama up -d ollama
  fi
else
  echo '== Step 2: Check Codex CLI login =='
  if command -v codex >/dev/null 2>&1; then
    codex login status || echo 'Run codex login or codex login --device-auth before AI generation.'
  else
    echo 'Codex CLI not found. Install/configure it, then run codex login.'
  fi
fi
echo '== Step 3: Verify pipeline prerequisites =='
python -m qa_pipeline.cli doctor
