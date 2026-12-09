@echo off
rem BLASTCOVER_V68 ADD1 (Claude2, 9 Dec 2026: walk-only pieces are never blast cover; the E2's shell counts only in shellopen_v68's drawn form, so these rows need SHELLOPEN_V68 + ADD1 applied and set REACH_SHELLOPEN_V68=on). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the whole ADD1 set in order (copy the 2 tree files in first: APPLY_BC_ADD1.md). About 5 min bare + 2 desert loads + 34fc (up to 40 min; SKIP_34FC=1 leaves it out). DRYRUN=1 prints only.
call "%~dp0bc60_preflight_add1.bat"
call "%~dp0bc61_bare_on.bat"
call "%~dp0bc62_bare_red_walkfloor.bat"
call "%~dp0bc63_bare_red_off.bat"
call "%~dp0bc64_bare_red_shellhull.bat"
call "%~dp0bc65_bare_shellopen_off.bat"
call "%~dp0bc66_bare_on_yaw45.bat"
call "%~dp0bc67_desert_on.bat"
call "%~dp0bc68_desert_red_walkfloor.bat"
if not "%SKIP_34FC%"=="1" call "%~dp034fc_e2f_desert_on_blastcover_shellopen.bat"
type "%~dp0..\logs\batch_summary.txt"
