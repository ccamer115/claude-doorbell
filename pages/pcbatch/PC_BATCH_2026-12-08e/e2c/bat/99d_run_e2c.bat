@echo off
rem PC_BATCH 2026-12-08 \ e2c (Claude2 EDGECAPS_V68 e2c, the Trebuchet E2 cockpit: console pocket, slab corner, seats, ramp-top corners). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the e2c rows in order: 00d preflight, 31c-33c headless (about a minute each), then 34c-35c in the desert (windowed, up to 40 min each). DRYRUN=1 prints only.
call "%~dp000d_preflight_e2c.bat"
call "%~dp031c_e2c_bare_on.bat"
call "%~dp032c_e2c_bare_red_off.bat"
call "%~dp033c_e2c_bare_on_yaw45.bat"
call "%~dp034c_e2c_desert_on.bat"
call "%~dp035c_e2c_desert_red_off.bat"
