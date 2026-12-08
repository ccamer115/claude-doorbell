@echo off
rem PC_BATCH 2026-12-08 \ e2 (Claude2 EDGECAPS_V68 E2, the Trebuchet E2 interior). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the e2 bare rows in order (00b preflight first; 31-33 are headless, under a minute each). Rows 34-35 are optional (E2BIND). DRYRUN=1 prints only.
call "%~dp000b_preflight_e2.bat"
call "%~dp031_e2_bare_on.bat"
call "%~dp032_e2_bare_red_off.bat"
call "%~dp033_e2_bare_on_yaw45.bat"
