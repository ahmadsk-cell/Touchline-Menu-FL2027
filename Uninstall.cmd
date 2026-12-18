@echo off
setlocal DisableDelayedExpansion
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup.ps1" -Restore
set "rc=%ERRORLEVEL%"
pause
exit /b %rc%
