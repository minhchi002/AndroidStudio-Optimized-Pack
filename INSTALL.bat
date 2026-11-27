@echo off
chcp 65001 >nul
title Cai dat Android Studio Optimized Pack
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1"
echo.
pause
