$ErrorActionPreference = "Stop"
$env:AIQA_VDI_MODE = "true"
$env:AIQA_RUNTIME_MODE = "gui-first-vdi"
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
Set-Location $PSScriptRoot
python .\RUN_GUI_FIRST.py
