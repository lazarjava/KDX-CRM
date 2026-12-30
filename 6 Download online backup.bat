@echo off
setlocal
cd /d "%~dp0"
title Download online backup
set "SSH=%SystemRoot%\System32\OpenSSH\ssh.exe"
if not exist "%SSH%" (
  echo This PC is missing the Windows "OpenSSH Client". Open Settings, search for Optional features,
  echo add "OpenSSH Client", then double-click this file again.
  pause
  exit /b 1
)
echo.
echo This makes a fresh backup on the server and saves a copy on this PC.
echo.
if exist "server.txt" set /p IP=<"server.txt"
if defined IP echo The last server was %IP%. Press Enter to use it again.
set /p IP=Server IP address: 
if not defined IP exit /b 1
if not exist "online-backups" mkdir "online-backups"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd-HHmm"') do set STAMP=%%i
set "OUT=online-backups\kdx-online-%STAMP%.tar"
echo.
echo Type the SERVER password and press Enter. Nothing shows while you type.
"%SSH%" -o StrictHostKeyChecking=accept-new root@%IP% "bash /opt/kdx/app/deploy/server_backup.sh" > "%OUT%"
if errorlevel 1 (
  echo The backup did not finish.
  del "%OUT%" >nul 2>nul
) else (
  echo.
  echo Saved: %OUT%
  echo It holds salaries and the encryption key. Keep it private.
)
pause
