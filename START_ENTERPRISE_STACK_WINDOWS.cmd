@echo off
setlocal
cd /d "%~dp0"
echo Starting mandatory enterprise Docker stack...
docker compose -f infra\docker\docker-compose.yml up -d
if errorlevel 1 (
  echo Docker stack failed. Check Docker Desktop and run: docker compose -f infra\docker\docker-compose.yml config
  pause
  exit /b 1
)
echo.
echo Stack started. Useful URLs:
echo GUI local:     http://127.0.0.1:8080  ^(start with START_GUI_WINDOWS.cmd^)
echo Grafana:       http://localhost:3001
 echo Prometheus:   http://localhost:9090
echo Langfuse:      http://localhost:3002
echo LangSmith bridge: http://localhost:3003
echo MinIO console: http://localhost:9001
echo Playwright MCP: http://localhost:8931
echo Jira MCP:      http://localhost:8812
echo GitHub MCP:    http://localhost:8811
echo.
docker compose -f infra\docker\docker-compose.yml ps
pause
