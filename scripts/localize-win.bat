@echo off
setlocal EnableExtensions
cd /d "%~dp0"
set "ENTRY_PS1=%~dp0localize-win.ps1"
set "ARG_FILE=%TEMP%\cursor_zh_install_arg.txt"
if "%~1"=="" goto cleararg
if /I "%~1"=="--no-wt" goto afterarg
> "%ARG_FILE%" echo "%~1"
goto afterarg
:cleararg
del /q "%ARG_FILE%" >nul 2>&1
:afterarg

if not exist "%ENTRY_PS1%" (
  echo.
  echo   x 未找到脚本：%ENTRY_PS1%
  echo.
  pause
  exit /b 1
)

rem 直接启动 PowerShell 窗口运行脚本，避免按下 Ctrl+C 时 cmd 弹出 Terminate batch job 提示。
if /I "%~1"=="--no-wt" goto run_here

where wt.exe >nul 2>&1
if errorlevel 1 goto plain
powershell -NoProfile -Command "if (@(Get-Process -Name WindowsTerminal -ErrorAction SilentlyContinue | Where-Object { -not $_.Responding }).Count -gt 0) { exit 1 }" >nul 2>&1
if errorlevel 1 goto plain
wt.exe -d "%CD%" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ENTRY_PS1%"
if errorlevel 1 goto plain
exit /b 0

:plain
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ENTRY_PS1%"
exit /b 0

:run_here
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ENTRY_PS1%"
exit /b %ERRORLEVEL%
