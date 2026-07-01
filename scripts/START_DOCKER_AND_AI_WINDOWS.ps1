param(
  [ValidateSet('codex','ollama')][string]$Provider = 'codex',
  [string]$Model = 'llama3'
)
$ErrorActionPreference = 'Continue'
Write-Host '== Step 1: Start Docker enterprise stack ==' -ForegroundColor Cyan
docker compose -f infra/docker/docker-compose.yml up -d redis postgres qdrant minio
if ($LASTEXITCODE -ne 0) { Write-Host 'Docker stack did not start. Check Docker Desktop is running.' -ForegroundColor Yellow }

if ($Provider -eq 'ollama') {
  Write-Host '== Step 2: Start/check Ollama ==' -ForegroundColor Cyan
  if (Get-Command ollama -ErrorAction SilentlyContinue) {
    ollama pull $Model
    Start-Process -WindowStyle Minimized -FilePath 'ollama' -ArgumentList 'serve' -ErrorAction SilentlyContinue
  } else {
    docker compose -f infra/docker/docker-compose.yml --profile ollama up -d ollama
  }
} else {
  Write-Host '== Step 2: Check Codex CLI login ==' -ForegroundColor Cyan
  if (Get-Command codex -ErrorAction SilentlyContinue) {
    codex login status
    if ($LASTEXITCODE -ne 0) { Write-Host 'Run codex login or codex login --device-auth before AI generation.' -ForegroundColor Yellow }
  } else {
    Write-Host 'Codex CLI not found. Install/configure it, then run codex login.' -ForegroundColor Yellow
  }
}

Write-Host '== Step 3: Verify pipeline prerequisites ==' -ForegroundColor Cyan
python -m qa_pipeline.cli doctor
