@echo off
setlocal EnableExtensions

REM Optional: removes Windows downloaded-file blocking marker from scripts in this folder.
REM This is useful when ZIP files downloaded from browser mark .ps1 files as unsafe.

cd /d "%~dp0"
echo Unblocking PowerShell scripts under: %CD%
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -Path . -Recurse -Include *.ps1,*.psm1,*.psd1 -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue; Write-Host 'Done.'"
echo.
echo You can now run either:
echo   .\START_GUI_WINDOWS.cmd
echo or:
echo   powershell -ExecutionPolicy Bypass -File .\START_GUI_WINDOWS.ps1
pause
