@echo off
rem Y9 wrapper: RUN_PC_ROWS.bat <block A|B|C|D|E|ALL> [more args, e.g. -Only A1,B5 or -NoReds or -Preflight]
rem Run from the game tree root. Set GODOT to the Godot 4.7.2 console exe first (or pass -Godot <path>). Exit code: 0 no FAIL, 1 a FAIL/TIMEOUT, 2 bad args.
if "%~1"=="" (echo usage: RUN_PC_ROWS.bat A^|B^|C^|D^|E^|ALL [args] & exit /b 2)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PC_ROWS_TUE.ps1" -Block %*
exit /b %ERRORLEVEL%
