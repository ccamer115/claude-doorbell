@echo off
rem PC_BATCH 2026-12-09 \ eleph_side (Claude2 EDGECAPS_V68 ELEPHANT SIDE addendum: the same walk-only wedge along the platform's two sides and bow end; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the set in order (copy the tree files in first: APPLY_SIDE.md). About 40 min.
call "%~dp000s_preflight_side.bat"
call "%~dp036k_eleph_bare_on.bat"
call "%~dp037k_eleph_bare_red_off.bat"
call "%~dp038k_eleph_bare_red_nowedge.bat"
call "%~dp039k_eleph_bare_red_noside.bat"
type "%~dp0..\logs\batch_summary.txt"
