@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"
title ADB Wireless Smart Connect

set "SCRIPT=%~dp0adb-wireless-qr-pair.ps1"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
set "EXITCODE=%ERRORLEVEL%"

echo.
if "%EXITCODE%"=="0" (
    echo [INFO] Completed.
    echo [INFO] Current adb devices:
    "C:\Users\Sharoobi\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
    pause
    exit /b 0
)

echo [ERROR] Failed with exit code %EXITCODE%.
echo [INFO] If your phone already shows this laptop under Paired devices, do not rescan QR first.
echo [INFO] Instead toggle Wireless debugging off and on, then run this file again.
pause
exit /b %EXITCODE%
