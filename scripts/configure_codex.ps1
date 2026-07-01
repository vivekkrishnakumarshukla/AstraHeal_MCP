$ErrorActionPreference = "Stop"
$codex = Get-Command codex -ErrorAction SilentlyContinue
if (-not $codex) {
  Write-Host "Codex CLI not found. Install it first, then rerun this script."
  Write-Host "Common install option: npm install -g @openai/codex"
  exit 1
}
codex login status
if ($LASTEXITCODE -ne 0) { codex login }
codex login status
