@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Update-Hermes-MSIX.ps1" -PackageRoot "%~dp0" %*
if errorlevel 1 (
  echo Hermes MSIX update failed. Read the message above.
  pause
  exit /b 1
)
pause
