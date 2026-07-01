param(
  [switch]$NoBrowser,
  [switch]$SkipInstall,
  [switch]$Reinstall,
  [int]$Port = 8080
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$argsList = @("RUN_GUI_FIRST.py", "--port", "$Port")
if ($NoBrowser) { $argsList += "--no-browser" }
if ($SkipInstall) { $argsList += "--skip-install" }
if ($Reinstall) { $argsList += "--reinstall" }
$pyLauncher = Get-Command py -ErrorAction SilentlyContinue
if ($pyLauncher) {
  & py -3 @argsList
} else {
  & python @argsList
}
