@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the whole set in order (copy the tree files in first: APPLY_BLASTCOVER.md). About 5 min bare + 2 desert loads.
call "%~dp0bc00_preflight.bat"
call "%~dp0bc01_hook_apply.bat"
call "%~dp0bc51_bare_on.bat"
call "%~dp0bc52_bare_red_off.bat"
call "%~dp0bc53_bare_red_shellhull.bat"
call "%~dp0bc54_bare_on_yaw45.bat"
call "%~dp0bc57_putback_hooks_out.bat"
call "%~dp0bc55_desert_on.bat"
call "%~dp0bc56_desert_red_off.bat"
type "%~dp0..\logs\batch_summary.txt"
