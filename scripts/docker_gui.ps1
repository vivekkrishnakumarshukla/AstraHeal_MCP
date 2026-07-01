$ErrorActionPreference = "Stop"
docker compose -f infra/docker/docker-compose.yml --profile app up --build pipeline-gui
