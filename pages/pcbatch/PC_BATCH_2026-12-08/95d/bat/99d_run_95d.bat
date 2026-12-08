@echo off
rem PC_BATCH 2026-12-08 \ 95d (Claude2 EDGECAPS_V68 95d). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the 95d rows in order, 10 min cooldown between rows (00d preflight first). DRYRUN=1 prints only.
call "%~dp000d_preflight.bat"
call "%~dp001d_rear95_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp002d_rear95_off.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp016_rear95_stand_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp017_rear95_stand_red_off.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp018_rescue_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp019_rescue_red_unstickoff.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp020_fbwalk_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp021_fbwalk_red_off.bat"
