@echo off
rem PC_BATCH 2026-12-08 \ e2b (Claude2 EDGECAPS_V68 e2b, the Trebuchet E2 interior after the PC row 34 lock). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the e2b rows in order: 00c preflight, 31b-33b headless (about a minute each), then 34b-35b in the desert (windowed, up to 40 min each). DRYRUN=1 prints only.
call "%~dp000c_preflight_e2b.bat"
call "%~dp031b_e2b_bare_on.bat"
call "%~dp032b_e2b_bare_red_off.bat"
call "%~dp033b_e2b_bare_on_yaw45.bat"
call "%~dp034b_e2b_desert_on.bat"
call "%~dp035b_e2b_desert_red_off.bat"
