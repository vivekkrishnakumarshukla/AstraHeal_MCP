$ErrorActionPreference = "Stop"
docker compose -f infra/docker/docker-compose.yml up -d redis postgres qdrant minio
