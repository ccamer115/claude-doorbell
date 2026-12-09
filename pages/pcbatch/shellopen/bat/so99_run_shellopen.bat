@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the whole set in order (copy the tree files in first: APPLY_SHELLOPEN.md). About 3 min bare + 3 desert loads (34s about 25 min).
call "%~dp0so00_preflight.bat"
call "%~dp0so01_hook_apply.bat"
call "%~dp0so51_bare_on.bat"
call "%~dp0so52_bare_red_off.bat"
call "%~dp0so53_bare_on_yaw45.bat"
call "%~dp0so54_putback_hooks_out.bat"
call "%~dp0bc51b_bare_on.bat"
call "%~dp0bc52b_bare_red_off.bat"
call "%~dp0bc53b_bare_red_shellhull.bat"
call "%~dp0bc54b_bare_on_yaw45.bat"
call "%~dp0so55_desert_on.bat"
call "%~dp0so56_desert_red_off.bat"
call "%~dp034s_e2e_desert_on_shellopen.bat"
type "%~dp0..\logs\batch_summary.txt"
