$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
Set-Location $RepoRoot
chcp 65001 | Out-Null
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
$env:LC_ALL = "C.UTF-8"
$env:LANG = "C.UTF-8"
$HostName = if ($env:GUI_HOST) { $env:GUI_HOST } else { "127.0.0.1" }
$Port = if ($env:GUI_PORT) { [int]$env:GUI_PORT } else { 8080 }
python -m qa_pipeline.cli serve-gui --host $HostName --port $Port
