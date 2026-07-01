@echo off
setlocal
cd /d "%~dp0"
title AI QA GUI - LOCAL PC MODE - 127.0.0.1:8080
echo ============================================================
echo  Agentic AI QA - Local PC Mode
echo ============================================================
echo This mode is for laptop/desktop/local VM use.
echo GUI: http://127.0.0.1:8080
echo After GUI opens, select Runtime Mode = Local PC.
echo ============================================================
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 RUN_GUI_FIRST.py --host 127.0.0.1 --port 8080 %*
) else (
  python RUN_GUI_FIRST.py --host 127.0.0.1 --port 8080 %*
)
pause
