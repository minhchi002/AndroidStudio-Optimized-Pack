@echo off
chcp 65001 >nul
title Go cai dat Android Studio Optimized Pack
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\uninstall.ps1"
echo.
pause
