@echo off
cd /d "%~dp0"
title Backup KDX CRM
if not exist ".venv\Scripts\python.exe" (
  echo Please double-click "1 Install KDX CRM" first.
  pause
  exit /b 1
)
.venv\Scripts\python.exe manage.py backup
pause
