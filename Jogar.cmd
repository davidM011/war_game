@echo off
setlocal
set "ENGINE=D:\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
if exist "%ENGINE%" (
  start "" "%ENGINE%" --path "%~dp0."
) else (
  godot --path "%~dp0."
  if errorlevel 1 pause
)
