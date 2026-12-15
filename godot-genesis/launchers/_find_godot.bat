@echo off
if defined GODOT_EXE if exist "%GODOT_EXE%" exit /b 0
for /f "delims=" %%I in ('where godot 2^>nul') do (
  set "GODOT_EXE=%%I"
  exit /b 0
)
if exist "X:\Pi\tools\godot_win64\Godot_v4.7.2-stable_win64.exe" (
  set "GODOT_EXE=X:\Pi\tools\godot_win64\Godot_v4.7.2-stable_win64.exe"
  exit /b 0
)
if exist "%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe" (
  set "GODOT_EXE=%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe"
  exit /b 0
)
echo Godot 4.7.2 was not found on PATH or in X:\Pi\tools\godot_win64\ or Downloads.
echo Set GODOT_EXE or add Godot 4.7.2 to PATH, then try again.
pause
exit /b 1
