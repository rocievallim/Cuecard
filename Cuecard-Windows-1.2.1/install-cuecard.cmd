@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0Cuecard.exe" (
  if exist "%~dp0build\Cuecard.exe" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Payload "%~dp0build"
  ) else (
    echo Run build.cmd first, or download the compiled Windows release.
    pause
    exit /b 1
  )
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Payload "%~dp0."
)
if errorlevel 1 (
  echo Cuecard could not be installed. Read the error above.
  pause
  exit /b 1
)
