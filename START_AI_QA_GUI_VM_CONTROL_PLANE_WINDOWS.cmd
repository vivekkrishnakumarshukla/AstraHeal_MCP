@echo off
setlocal
cd /d "%~dp0"
title AI QA GUI - VM CONTROL PLANE MODE - 0.0.0.0:8080
echo ============================================================
echo  Agentic AI QA - VM Control Plane Mode
echo ============================================================
echo This mode is for a central VM accessed by user VDIs.
echo GUI local on VM: http://127.0.0.1:8080
echo GUI from VDI:   http://VM-IP:8080
echo After GUI opens, select Runtime Mode = VM Control Plane.
echo ============================================================
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 RUN_GUI_FIRST.py --host 0.0.0.0 --port 8080 %*
) else (
  python RUN_GUI_FIRST.py --host 0.0.0.0 --port 8080 %*
)
pause
