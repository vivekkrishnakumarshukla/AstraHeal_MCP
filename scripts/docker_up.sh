#!/usr/bin/env bash
set -euo pipefail
docker compose -f infra/docker/docker-compose.yml up -d redis postgres qdrant minio
