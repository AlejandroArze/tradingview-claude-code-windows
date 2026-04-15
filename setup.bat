@echo off
REM Wrapper que corre el setup de PowerShell saltando la execution policy.
REM El usuario solo tiene que hacer doble clic a este archivo.

echo ================================================
echo  TradingView + Claude Code - Setup automatico
echo ================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"

echo.
pause
