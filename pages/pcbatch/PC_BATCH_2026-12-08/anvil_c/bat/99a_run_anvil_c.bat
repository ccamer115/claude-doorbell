@echo off
rem PC_BATCH 2026-12-08 \ anvil_c (Claude2 EDGECAPS_V68 ANVIL_c). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the anvil_c rows in order, 10 min cooldown between rows (00a preflight first). DRYRUN=1 prints only.
call "%~dp000a_preflight.bat"
call "%~dp028_anvilc_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp029_anvilc_red_off.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp030_anvilc_merged_on.bat"
