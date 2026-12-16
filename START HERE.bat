@echo off
title Roll a Toilet Paper for an Egg - Rojo
cd /d "%~dp0"
echo ================================================
echo   Getting the newest version from GitHub...
echo ================================================
git pull
echo.
rem (the rest lives in tools\start-rojo.bat so it can be updated by git pull safely)
call "%~dp0tools\start-rojo.bat"
