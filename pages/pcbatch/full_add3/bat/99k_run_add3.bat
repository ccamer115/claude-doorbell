@echo off
rem PC_BATCH 2026-12-08 \ full_add3 (Claude2 EDGECAPS_V68 FULL ADDENDUM 3). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the preflight, then 16k (green) and 17k (red). Windowed desert, Rim ON, about 10 min each (timeout 25 min). DRYRUN=1 prints only.
call "%~dp000k_preflight_add3.bat"
call "%~dp016k_rear95_press_on.bat"
call "%~dp017k_rear95_press_red_off.bat"
