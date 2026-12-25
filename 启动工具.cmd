@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set "MENU_PS1=%~dp0scripts\menu.ps1"
if not exist "%MENU_PS1%" (
  echo.
  echo   x 未找到启动菜单：%MENU_PS1%
  echo.
  pause
  exit /b 1
)

if /I "%~1"=="--no-wt" goto run_here

rem 直接启动 PowerShell 窗口运行菜单，避免按下 Ctrl+C 时 cmd 弹出 Terminate batch job 提示。
where wt.exe >nul 2>&1
if errorlevel 1 goto fallback
powershell -NoProfile -Command "if (@(Get-Process -Name WindowsTerminal -ErrorAction SilentlyContinue | Where-Object { -not $_.Responding }).Count -gt 0) { exit 1 }" >nul 2>&1
if errorlevel 1 goto fallback
wt.exe -d "%CD%" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%MENU_PS1%"
if errorlevel 1 goto fallback
exit /b 0

:fallback
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%MENU_PS1%"
exit /b 0

:run_here
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%MENU_PS1%"
exit /b %ERRORLEVEL%
