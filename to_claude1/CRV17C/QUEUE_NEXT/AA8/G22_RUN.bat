@echo off
rem G22_RUN.bat (AA8, BB8 Windows read): runs G22_RUN.ps1 from the game tree root. Fiction: a video game.
rem   G22_RUN.bat <Godot console exe> <QUEUE_NEXT kit folder> [-From Axx] [-Only Axx] [-NoStop] [-GitBash <bash.exe>]
rem Exit: 0 = run ended with no stop, 1 = STOPPED at a fail (see logs\G22_RUN\<stamp>\SUMMARY.txt), 2 = preflight or usage.
setlocal EnableExtensions
if "%~2"=="" (echo usage: G22_RUN.bat ^<godot console exe^> ^<kit folder^> [-From Axx] [-Only Axx] [-NoStop] & exit /b 2)
set "G22_GODOT=%~1"
set "G22_KIT=%~2"
rem a trailing backslash before the closing quote would escape it in the PowerShell command line
if "%G22_KIT:~-1%"=="\" set "G22_KIT=%G22_KIT:~0,-1%"
set "G22_REST="
shift
shift
:more
if "%~1"=="" goto run
set "G22_REST=%G22_REST% %1"
shift
goto more
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0G22_RUN.ps1" -Godot "%G22_GODOT%" -Kit "%G22_KIT%" %G22_REST%
exit /b %errorlevel%
