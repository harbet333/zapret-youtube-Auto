@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"

:: Elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)

set REMOVED=0

echo Removing autostart tasks...
echo.

schtasks /Delete /TN "Zapret Autotest" /F >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Task "Zapret Autotest" removed.
    set /a REMOVED+=1
) else (
    echo [--] Task "Zapret Autotest" not found.
)

schtasks /Delete /TN "Zapret Quick Fix" /F >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Task "Zapret Quick Fix" removed.
    set /a REMOVED+=1
) else (
    echo [--] Task "Zapret Quick Fix" not found.
)

echo.
if %REMOVED% gtr 0 (
    echo [OK] Done. %REMOVED% task(s) removed from autostart.
) else (
    echo [INFO] No zapret autostart tasks found.
)
echo.
pause
