@echo off
rem PC_BATCH 2026-12-08e \ trbeye (Claude2 L0: TRBEYE_V68 + TRBE2 PIT v2). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem order: preflight, rows 40t/41t (headless, seconds), 05t (green), 05r and 05p (reds; desert, up to 15 min each). Install first (01t_install.bat). DRYRUN=1 prints only.
call "%~dp000t_preflight.bat"
call "%~dp040t_trbeye_probe.bat"
call "%~dp041t_trbeye_probe_red.bat"
call "%~dp005t_pit_on.bat"
call "%~dp005r_pit_red_trbeyeoff.bat"
call "%~dp005p_e2_pit_red_eye.bat"
