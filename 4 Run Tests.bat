@echo off
cd /d "%~dp0"
title Test KDX CRM
if not exist ".venv\Scripts\python.exe" (
  echo Please double-click "1 Install KDX CRM" first.
  pause
  exit /b 1
)
.venv\Scripts\python.exe manage.py test tests
pause
