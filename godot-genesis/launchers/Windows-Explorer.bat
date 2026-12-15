@echo off
setlocal
cd /d "%~dp0.."
call "%~dp0_find_godot.bat"
if errorlevel 1 exit /b 1
"%GODOT_EXE%" --rendering-method gl_compatibility --path . %* -- --quality=explorer
