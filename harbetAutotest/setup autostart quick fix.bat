@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"

:: Check target file exists
if not exist "%~dp0test quick fix.bat" (
    echo [ERROR] "test quick fix.bat" not found next to this script.
    pause
    exit /b 1
)

:: Elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)

:: Remove the other autostart task to avoid both running at logon
schtasks /Delete /TN "Zapret Autotest" /F >nul 2>&1

echo Registering autostart task for "test quick fix.bat"...
echo.
schtasks /Create /TN "Zapret Quick Fix" /TR "\"%~dp0test quick fix.bat\"" /SC ONLOGON /RL HIGHEST /F

if %errorlevel% equ 0 (
    echo.
    echo [OK] Task "Zapret Quick Fix" created.
    echo It runs "test quick fix.bat" on every logon with admin rights ^(no UAC prompt^).
) else (
    echo.
    echo [ERROR] Failed to create task.
)
echo.
pause
