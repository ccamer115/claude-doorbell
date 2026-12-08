@echo off
rem PC_BATCH 2026-12-08 \ full_add2 (Claude2 EDGECAPS_V68 FULL ADDENDUM 2). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the preflight, then 18e (green) and 19e (red), merge02_reach headless, up to 15 min each. Then re-run FULL's 31c / 32c / 33c from full\bat (unchanged .bats). DRYRUN=1 prints only.
call "%~dp000j_preflight_add2.bat"
call "%~dp018e_rescue_on.bat"
call "%~dp019e_rescue_red_unstickoff.bat"
