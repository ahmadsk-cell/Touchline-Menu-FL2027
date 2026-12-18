@echo off
setlocal DisableDelayedExpansion
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Patch.ps1"
set "rc=%ERRORLEVEL%"
pause
exit /b %rc%
