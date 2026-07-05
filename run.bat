@echo off
cd /d "%~dp0"
"%~dp0venv312\Scripts\python.exe" main.py
if errorlevel 1 pause
