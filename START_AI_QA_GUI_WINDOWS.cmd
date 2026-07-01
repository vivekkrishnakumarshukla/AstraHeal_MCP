@echo off
setlocal
cd /d "%~dp0"
title Agentic AI QA GUI - 127.0.0.1:8080
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 RUN_GUI_FIRST.py %*
) else (
  python RUN_GUI_FIRST.py %*
)
pause
