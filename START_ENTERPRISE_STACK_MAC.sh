#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "Starting mandatory enterprise Docker stack..."
docker compose -f infra/docker/docker-compose.yml up -d
docker compose -f infra/docker/docker-compose.yml ps
cat <<'EOF'
Useful URLs:
- GUI local: http://127.0.0.1:8080 (start with ./START_GUI_MAC.sh)
- Grafana: http://localhost:3001
- Prometheus: http://localhost:9090
- Langfuse: http://localhost:3002
- LangSmith bridge: http://localhost:3003
- MinIO console: http://localhost:9001
- Playwright MCP: http://localhost:8931
- Jira MCP: http://localhost:8812
- GitHub MCP: http://localhost:8811
EOF
