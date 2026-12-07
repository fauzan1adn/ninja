@echo off
setlocal
title Ninja Saga Mission Runner
if not exist "%~dp0.runtime\Scripts\pythonw.exe" goto setup
"%~dp0.runtime\Scripts\python.exe" -c "import tkinter,curl_cffi,pyamf" >nul 2>&1
if errorlevel 1 goto setup
goto launch
:setup
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
if errorlevel 1 (
    echo Setup gagal. Jalankan 01-Install.bat dan periksa pesannya.
    pause
    exit /b 1
)
:launch
start "Ninja Saga Mission Runner" "%~dp0.runtime\Scripts\pythonw.exe" "%~dp0mission_app.py"
exit /b 0
