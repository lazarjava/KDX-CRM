@echo off
cd /d "%~dp0"
title Install KDX CRM
set PY=
where py >nul 2>nul && set PY=py -3
if not defined PY (
  python --version >nul 2>nul && set PY=python
)
if not defined PY (
  echo Python is not installed on this PC.
  echo The download page will open now. Install it, tick "Add python.exe to PATH", then run this file again.
  start https://www.python.org/downloads/
  pause
  exit /b 1
)
%PY% setup_local.py
pause
