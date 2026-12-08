@echo off
rem PC_BATCH 2026-12-08 \ full_add1 (Claude2 EDGECAPS_V68 FULL ADDENDUM 1). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the preflight, then 36i (green) and 37i (red). Headless, about 5-15 min each. DRYRUN=1 prints only.
call "%~dp000i_preflight_add1.bat"
call "%~dp036i_eleph_bare_on.bat"
call "%~dp037i_eleph_bare_red_off.bat"
