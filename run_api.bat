@echo off
cd /d "%~dp0"
"%~dp0venv312\Scripts\python.exe" run_api.py
if errorlevel 1 pause
