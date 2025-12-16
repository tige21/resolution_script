@echo off
REM Quick start script for Resolution Switcher
REM This will launch the script with admin privileges in hidden mode

cd /d "%~dp0"
wscript.exe "%~dp0run_hidden.vbs"

echo Resolution Switcher started!
echo Check system tray or Task Manager for python.exe process
timeout /t 3
