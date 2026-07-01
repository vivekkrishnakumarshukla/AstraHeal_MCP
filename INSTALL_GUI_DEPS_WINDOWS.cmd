@echo off
setlocal EnableExtensions
cd /d "%~dp0"
chcp 65001 >NUL
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
set PYTHONPATH=%CD%

if not exist ".venv\Scripts\python.exe" (
  echo Creating .venv...
  py -3 -m venv .venv 2>NUL
  if errorlevel 1 python -m venv .venv
)
call ".venv\Scripts\activate.bat"
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .
python -c "import fastapi, uvicorn, multipart, qa_pipeline.gui.app; print('All GUI dependencies are installed: OK')"
if errorlevel 1 (
  echo Dependency verification failed.
  pause
  exit /b 1
)
echo Dependencies installed successfully.
pause
