@echo off
title Roll a Toilet Paper for an Egg - Rojo
cd /d "%~dp0"
echo ================================================
echo   Getting the newest version from GitHub...
echo ================================================
git pull
echo.
echo ================================================
echo   Starting Rojo. LEAVE THIS WINDOW OPEN.
echo   Now go to Roblox Studio: Plugins, Rojo, Connect.
echo   (If it says the port is in use, close the other
echo    Rojo window first, then double-click this again.)
echo ================================================
echo.
rojo.exe serve
echo.
pause
