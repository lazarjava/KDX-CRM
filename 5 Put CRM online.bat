@echo off
setlocal
cd /d "%~dp0"
title Put KDX CRM online
set "SSH=%SystemRoot%\System32\OpenSSH\ssh.exe"
if not exist "%SSH%" (
  echo This PC is missing the Windows "OpenSSH Client". Open Settings, search for Optional features,
  echo add "OpenSSH Client", then double-click this file again.
  pause
  exit /b 1
)
echo.
echo This installs or updates KDX CRM on your online server.
echo.
if exist "server.txt" set /p IP=<"server.txt"
if defined IP echo The last server was %IP%. Press Enter to use it again.
set /p IP=Server IP address: 
if not defined IP exit /b 1
set /p DOMAIN=Web address, for example crm.example.com: 
set /p EMAIL=Your email address: 
echo.
echo   1 = Demo data, for testing
echo   2 = Real use. Starts empty and clears any demo data. Real data is always kept.
set CHOICE=
set /p CHOICE=Type 1 or 2: 
set MODE=
if "%CHOICE%"=="1" set MODE=demo
if "%CHOICE%"=="2" set MODE=real
if not defined MODE (
  echo Please run this again and type 1 or 2.
  pause
  exit /b 1
)
>"server.txt" echo %IP%
echo.
echo Packing the program...
set "PACK=%TEMP%\kdx-online.tgz"
"%SystemRoot%\System32\tar.exe" --exclude=./.venv --exclude=./.env --exclude=./data --exclude=./logs --exclude=./backups --exclude=./private_media --exclude=./staticfiles --exclude=./online-backups -czf "%PACK%" .
if errorlevel 1 (
  echo The program could not be packed.
  pause
  exit /b 1
)
echo.
echo Now type the SERVER password and press Enter. Nothing shows while you type. That is normal.
echo.
"%SSH%" -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30 root@%IP% "rm -rf /root/kdx-new && mkdir /root/kdx-new && tar -xzf - -C /root/kdx-new && bash /root/kdx-new/deploy/server_setup.sh %DOMAIN% %EMAIL% %MODE%" < "%PACK%"
if errorlevel 1 echo It did not finish. Take a photo of this window and send it for help.
del "%PACK%" >nul 2>nul
echo.
pause
