@echo off
rem PC_BATCH 2026-12-08 \ eleph (Claude2 EDGECAPS_V68 Elephant: walk-only caps at the tracks, the track ends and the lowered ramp). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the Elephant rows in order: 00h preflight, 36h (switch on, cloud 4.5 min), 37h (the red: switch off, cloud 8 min). Both headless. DRYRUN=1 prints only.
call "%~dp000h_preflight_eleph.bat"
call "%~dp036h_eleph_bare_on.bat"
call "%~dp037h_eleph_bare_red_off.bat"
