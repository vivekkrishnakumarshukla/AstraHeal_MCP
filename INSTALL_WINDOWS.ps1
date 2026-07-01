$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot
chcp 65001 | Out-Null
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
$env:LC_ALL = "C.UTF-8"
$env:LANG = "C.UTF-8"
Write-Host "Repo root: $RepoRoot"
if (-not (Test-Path "qa_pipeline")) { throw "qa_pipeline folder not found. Run this script from the extracted repo root." }
if (-not (Test-Path ".venv")) { python -m venv .venv }
. .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .
if (Get-Command npm.cmd -ErrorAction SilentlyContinue) {
  Push-Location generated-playwright
  npm install
  npx playwright install chromium
  Pop-Location
} else {
  Write-Warning "npm not found. Install Node.js LTS, reopen terminal, then run: cd generated-playwright; npm install; npx playwright install chromium"
}
python -m qa_pipeline.cli doctor
Write-Host "Install complete. Start GUI with: .\START_GUI_WINDOWS.ps1"
