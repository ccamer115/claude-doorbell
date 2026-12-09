@echo off
rem PC_BATCH 2026-12-09 \ eleph_riser (Claude2 EDGECAPS_V68 ELEPHANT RISER addendum: a walk-only wedge up the bay -> platform riser; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the set in order (copy the tree files in first: APPLY_RISER.md). About 15-25 min.
call "%~dp000r_preflight_riser.bat"
call "%~dp036j_eleph_bare_on.bat"
call "%~dp037j_eleph_bare_red_off.bat"
call "%~dp038j_eleph_bare_red_nowedge.bat"
type "%~dp0..\logs\batch_summary.txt"
