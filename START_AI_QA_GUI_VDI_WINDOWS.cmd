@echo off
setlocal
REM GUI-first launcher for client-hosted VDI / VMware Horizon Windows desktops.
REM Runs only the local GUI on 127.0.0.1:8080. All Docker, Codex, framework execution,
REM RCA, self-healing, and reports are controlled from the browser GUI.
set AIQA_VDI_MODE=true
set AIQA_RUNTIME_MODE=gui-first-vdi
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
cd /d "%~dp0"
python RUN_GUI_FIRST.py
if errorlevel 1 (
  echo.
  echo Python launcher failed. Try: py RUN_GUI_FIRST.py
  py RUN_GUI_FIRST.py
)
pause
