@echo off
rem PC_BATCH 2026-12-09 \ eleph_riser (Claude2 EDGECAPS_V68 ELEPHANT RISER addendum: a walk-only wedge up the bay -> platform riser; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: switch on, the riser wedge's shape taken off the walk body after the build (redwedge=1; CAPS still 56/56). Expect FAIL only on ROUTES (STOPPED 2: route 14 standing and crouched) and RISER FAIL; everything else as 36j.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 38j_eleph_bare_red_nowedge -Script res://tests/v68/edgecaps/probe_eleph_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "redwedge=1" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_TOEWEDGE_V66=on;REACH_EDGECAPS_V68=on" -Grep "ELEDGE68" -TimeoutS 2400
