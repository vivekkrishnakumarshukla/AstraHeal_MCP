$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
Set-Location $RepoRoot

Write-Host "Repo root: $RepoRoot"
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
  Write-Host "WARNING: npm not found in PATH. Install Node.js LTS, then reopen terminal. Skipping Playwright npm install."
} else {
  Push-Location generated-playwright
  npm install
  npx playwright install chromium
  Pop-Location
}

python -m qa_pipeline.cli doctor
