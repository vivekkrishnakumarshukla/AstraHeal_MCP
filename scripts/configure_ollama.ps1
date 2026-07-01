$ErrorActionPreference = "Stop"
$Model = if ($args.Count -gt 0) { $args[0] } else { "llama3" }
$ollama = Get-Command ollama -ErrorAction SilentlyContinue
if (-not $ollama) {
  Write-Host "Ollama CLI not found. Install Ollama or start Docker profile: docker compose -f infra/docker/docker-compose.yml --profile ollama up -d ollama"
  exit 1
}
ollama pull $Model
ollama list
