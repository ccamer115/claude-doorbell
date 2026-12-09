@echo off
rem PC_BATCH 2026-12-09 \ eleph_side (Claude2 EDGECAPS_V68 ELEPHANT SIDE addendum: the same walk-only wedge along the platform's two sides and bow end; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: switch on, the 7 side / bow / corner wedges taken off after the build (redside=1). Expect FAIL on the side and bow legs (SIDESTEPS FAIL), RISER ok.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 39k_eleph_bare_red_noside -Script res://tests/v68/edgecaps/probe_eleph_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "redside=1" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_TOEWEDGE_V66=on;REACH_EDGECAPS_V68=on" -Grep "ELEDGE68" -TimeoutS 2400
