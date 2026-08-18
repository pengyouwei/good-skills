: << 'CMDBLOCK'
@echo off
REM @sangfor-sop-suite:sangfor-sop/v1
REM Cross-platform polyglot wrapper (adapted from obra/superpowers hooks/run-hook.cmd).
REM Windows: cmd finds bash and runs extensionless hook scripts under this directory.
REM Unix: bash executes the tail of this file.
REM Usage: sangfor-sop-run-hook.cmd <script-base-name> [args...]

if "%~1"=="" (
  echo sangfor-sop-run-hook.cmd: missing script name >&2
  exit /b 1
)

set "HOOK_DIR=%~dp0"

if exist "C:\Program Files\Git\bin\bash.exe" (
  "C:\Program Files\Git\bin\bash.exe" "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
  exit /b %ERRORLEVEL%
)
if exist "C:\Program Files (x86)\Git\bin\bash.exe" (
  "C:\Program Files (x86)\Git\bin\bash.exe" "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
  exit /b %ERRORLEVEL%
)

where bash >nul 2>nul
if %ERRORLEVEL% equ 0 (
  bash "%HOOK_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
  exit /b %ERRORLEVEL%
)

REM No bash: run PowerShell-native hook if present (session tier on Windows).
if exist "%HOOK_DIR%%~1.ps1" (
  where pwsh >nul 2>nul
  if %ERRORLEVEL% equ 0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%HOOK_DIR%%~1.ps1" %2 %3 %4 %5 %6 %7 %8 %9
    exit /b %ERRORLEVEL%
  )
  powershell -NoProfile -ExecutionPolicy Bypass -File "%HOOK_DIR%%~1.ps1" %2 %3 %4 %5 %6 %7 %8 %9
  exit /b %ERRORLEVEL%
)

echo sangfor-sop-run-hook.cmd: no bash and no %~1.ps1 in %HOOK_DIR% >&2
exit /b 1
CMDBLOCK

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT_NAME="$1"
shift
exec bash "${SCRIPT_DIR}/${SCRIPT_NAME}" "$@"