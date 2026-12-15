@echo off
setlocal EnableExtensions
cd /d "%~dp0godot-genesis"
call "launchers\_find_godot.bat"
if errorlevel 1 exit /b 1

set "MODE=%~1"
set "EXTRA_ARGS="
if "%MODE%"=="" goto :menu
shift
:collect_args
if "%~1"=="" goto :dispatch
set "EXTRA_ARGS=%EXTRA_ARGS% %1"
shift
goto :collect_args

:dispatch
if /I "%MODE%"=="creator" goto :creator
if /I "%MODE%"=="explorer" goto :explorer
if /I "%MODE%"=="ultra" goto :ultra
if /I "%MODE%"=="almanac" goto :almanac
if /I "%MODE%"=="editor" goto :editor

:menu
cls
echo ============================================================
echo   WONDERFORGE : GENESIS + THE IMPOSSIBLE ALMANAC (Godot 4.7.2)
echo ============================================================
echo   Using Godot: %GODOT_EXE%
echo.
echo   [1] Play WonderForge Genesis - Creator (Recommended Desktop)
echo   [2] Play WonderForge Genesis - Explorer (Pi 4B Quality Preview)
echo   [3] Play WonderForge Genesis - Ultra (Forward+ Renderer)
echo   [4] Launch The Impossible Almanac Expansion Directly
echo   [5] Open Project in Godot Editor
echo   [Q] Quit
echo.
set "choice="
set /p "choice=Choose an option [1-5, default 1]: "
if "%choice%"=="" set "choice=1"
if "%choice%"=="1" goto :creator
if "%choice%"=="2" goto :explorer
if "%choice%"=="3" goto :ultra
if "%choice%"=="4" goto :almanac
if "%choice%"=="5" goto :editor
if /I "%choice%"=="Q" exit /b 0
goto :menu

:creator
echo Launching WonderForge Genesis (Creator)...
"%GODOT_EXE%" --rendering-method gl_compatibility --path .%EXTRA_ARGS% -- --quality=creator
exit /b %errorlevel%

:explorer
echo Launching WonderForge Genesis (Explorer / Pi Preview)...
"%GODOT_EXE%" --rendering-method gl_compatibility --path .%EXTRA_ARGS% -- --quality=explorer
exit /b %errorlevel%

:ultra
echo Launching WonderForge Genesis (Ultra / Forward+)...
"%GODOT_EXE%" --rendering-method forward_plus --path .%EXTRA_ARGS% -- --quality=ultra
exit /b %errorlevel%

:almanac
echo Launching The Impossible Almanac Expansion...
"%GODOT_EXE%" --rendering-method gl_compatibility --path .%EXTRA_ARGS% res://expansions/impossible_almanac/scenes/AlmanacMain.tscn -- --quality=creator
exit /b %errorlevel%

:editor
echo Opening WonderForge Genesis in Godot 4.7.2 Editor...
"%GODOT_EXE%" --path .%EXTRA_ARGS% --editor
exit /b %errorlevel%
