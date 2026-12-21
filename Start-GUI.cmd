@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File "%~dp0Subtitle-Downloader-GUI.ps1"
if errorlevel 1 (
  echo.
  echo The application could not start. Read USAGE.md for setup and unblocking instructions.
  pause
)
