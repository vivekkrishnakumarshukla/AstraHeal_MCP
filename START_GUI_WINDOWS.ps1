$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot
chcp 65001 | Out-Null
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
$env:LC_ALL = "C.UTF-8"
$env:LANG = "C.UTF-8"
$env:PYTHONPATH = $RepoRoot
if (-not (Test-Path "qa_pipeline")) { throw "qa_pipeline folder not found. Run this script from the extracted repo root." }
if (-not (Test-Path ".venv\Scripts\python.exe")) {
  Write-Host ".venv not found. Creating local Python virtual environment..."
  python -m venv .venv
}
. .\.venv\Scripts\Activate.ps1
try {
  python -c "import fastapi, uvicorn, multipart" | Out-Null
} catch {
  Write-Host "Installing/updating Python dependencies in local .venv..."
  python -m pip install --upgrade pip
  python -m pip install -r requirements.txt
  python -m pip install -e .
}
python -c "import qa_pipeline.gui.app; print('GUI dependency check: OK')"
python -m qa_pipeline.cli serve-gui --host 127.0.0.1 --port 8080
