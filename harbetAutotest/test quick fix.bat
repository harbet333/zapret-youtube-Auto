@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"

echo Starting test of current system state. If errors found, first working config will be installed.
echo.
start "" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0test quick fix.ps1" %*
