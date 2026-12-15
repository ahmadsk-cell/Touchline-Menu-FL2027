@echo off
cd /d "%~dp0"
echo Touchline Menu for FL 2027 installer
echo Close Football Life and Sider before continuing.
set "SIDER_PATH="
set /p "SIDER_PATH=Enter the full path to your SiderAddons folder: "
set "SIDER_PATH=%SIDER_PATH:"=%"
if not defined SIDER_PATH exit /b 1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" -SkipPalette -SiderDir "%SIDER_PATH%"
pause
