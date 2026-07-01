@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM Enterprise Windows-safe GUI launcher.
REM It creates/uses .venv and installs required dependencies so FastAPI upload forms work.

cd /d "%~dp0"
chcp 65001 >NUL

set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
set LC_ALL=C.UTF-8
set LANG=C.UTF-8
set PYTHONPATH=%CD%

if not exist "qa_pipeline" (
  echo ERROR: qa_pipeline folder not found. Please run this file from the extracted repo root.
  echo Current folder: %CD%
  pause
  exit /b 1
)

REM Prefer local .venv to avoid Anaconda/global Python dependency conflicts.
if not exist ".venv\Scripts\python.exe" (
  echo .venv not found. Creating local Python virtual environment...
  py -3 -m venv .venv 2>NUL
  if errorlevel 1 (
    python -m venv .venv
  )
  if errorlevel 1 (
    echo ERROR: Could not create .venv. Please install Python 3.11+ and retry.
    pause
    exit /b 1
  )
)

call ".venv\Scripts\activate.bat"

REM FastAPI Form/File upload endpoints require python-multipart.
REM Install dependencies when the venv is new or incomplete.
python -c "import fastapi, uvicorn, multipart" >NUL 2>NUL
if errorlevel 1 (
  echo Installing/updating Python dependencies in local .venv...
  python -m pip install --upgrade pip
  python -m pip install -r requirements.txt
  python -m pip install -e .
  if errorlevel 1 (
    echo ERROR: Dependency installation failed. Check network/proxy and pip output above.
    pause
    exit /b 1
  )
)

REM One final explicit guard for the most common GUI startup issue.
python -c "import multipart" >NUL 2>NUL
if errorlevel 1 (
  echo Installing missing python-multipart package...
  python -m pip install "python-multipart>=0.0.9,<1"
)

python -c "import qa_pipeline.gui.app; print('GUI dependency check: OK')"
if errorlevel 1 (
  echo ERROR: GUI import check failed. Please check the error above.
  pause
  exit /b 1
)

echo Starting AI QA Pipeline GUI...
echo Open: http://127.0.0.1:8080
echo Press CTRL+C to stop.
python -m qa_pipeline.cli serve-gui --host 127.0.0.1 --port 8080

if errorlevel 1 (
  echo.
  echo GUI failed to start. Please check the error above.
  pause
  exit /b 1
)
