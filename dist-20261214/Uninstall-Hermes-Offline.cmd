@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Hermes-Offline.ps1" -PackageRoot "%~dp0" -Uninstall
pause
