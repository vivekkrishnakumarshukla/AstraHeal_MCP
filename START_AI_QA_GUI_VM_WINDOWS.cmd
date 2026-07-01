@echo off
title AI QA VM Control Plane GUI
cd /d %~dp0
python RUN_GUI_FIRST.py --host 0.0.0.0 --port 8080
pause
