@echo off
setlocal DisableDelayedExpansion
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup.ps1" -SkipPalette
set "rc=%ERRORLEVEL%"
pause
exit /b %rc%
