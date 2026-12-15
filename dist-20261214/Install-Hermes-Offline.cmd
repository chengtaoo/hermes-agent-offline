@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Hermes-Offline.ps1" -PackageRoot "%~dp0"
if errorlevel 1 (
  echo Hermes offline installation failed. Read the message above.
  pause
  exit /b 1
)
echo Hermes offline installation completed.
pause
