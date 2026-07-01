@echo off
setlocal
cd /d "%~dp0"
echo ============================================================
echo  Agentic AI QA - Select Runtime Mode
echo ============================================================
echo 1. Local PC mode - use this on your laptop/local machine.
echo 2. VM Control Plane mode - use this on a central VM accessed by VDIs.
echo 3. VDI Agent package is downloaded from GUI Runner Agents tab, not started here.
echo ============================================================
set /p choice=Enter 1 or 2: 
if "%choice%"=="2" goto VM
:LOCAL
call START_AI_QA_GUI_LOCAL_WINDOWS.cmd
exit /b
:VM
call START_AI_QA_GUI_VM_CONTROL_PLANE_WINDOWS.cmd
exit /b
