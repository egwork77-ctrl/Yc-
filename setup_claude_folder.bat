@echo off
REM Create the Claude folders (Yuan Ze / Company / Dev) and copy this tool into Company\Monitoring.
REM Nothing is deleted or moved.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup_claude_folder.ps1"
pause
