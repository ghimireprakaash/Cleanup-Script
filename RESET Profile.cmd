@echo off
set "SCRIPT_NAME=CleanupProfile.ps1"
set "SCRIPT_PATH=%~dp0%SCRIPT_NAME%"

:: Elevate to Admin automatically
powershell -NoProfile -ExecutionPolicy Bypass -Command "& {Start-Process powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \""%SCRIPT_PATH%\""' -Verb RunAs}"