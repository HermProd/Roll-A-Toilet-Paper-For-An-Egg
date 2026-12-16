@echo off
rem Called by START HERE.bat (after git pull). Makes sure rojo.exe is the right version, then starts it.
cd /d "%~dp0.."
set ROJO_VERSION=7.8.0
set HAVE=none
if exist rojo.exe for /f "tokens=2" %%v in ('rojo.exe --version') do set HAVE=%%v
if "%HAVE%"=="%ROJO_VERSION%" goto run

echo ================================================
echo   Updating Rojo (%HAVE% to %ROJO_VERSION%)... one moment
echo ================================================
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol='Tls12'; Invoke-WebRequest -Uri 'https://github.com/rojo-rbx/rojo/releases/download/v%ROJO_VERSION%/rojo-%ROJO_VERSION%-windows-x86_64.zip' -OutFile 'rojo-download.zip'; Expand-Archive -Force 'rojo-download.zip' '.'; Remove-Item 'rojo-download.zip'"
set HAVE=none
if exist rojo.exe for /f "tokens=2" %%v in ('rojo.exe --version') do set HAVE=%%v
if "%HAVE%"=="%ROJO_VERSION%" (echo   Rojo updated!) else (echo   Could not update Rojo automatically. Tell Claude what this window says.)
echo.

:run
echo ================================================
echo   Starting Rojo %HAVE%. LEAVE THIS WINDOW OPEN.
echo   Now go to Roblox Studio: Plugins, Rojo, Connect.
echo   (If it says the port is in use, close the other
echo    Rojo window first, then double-click START HERE again.)
echo ================================================
echo.
rojo.exe serve
echo.
pause
