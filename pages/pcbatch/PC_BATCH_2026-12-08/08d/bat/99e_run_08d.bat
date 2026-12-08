@echo off
rem PC_BATCH 2026-12-08 \ 08d (Claude2 EDGECAPS_V68 08d). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the 08d rows in order, 10 min cooldown between rows (00e preflight first). DRYRUN=1 prints only.
call "%~dp000e_preflight.bat"
call "%~dp001e_lip95_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp002e_lip95_red_off.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp020e_lean_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp021e_lean_red_off.bat"
