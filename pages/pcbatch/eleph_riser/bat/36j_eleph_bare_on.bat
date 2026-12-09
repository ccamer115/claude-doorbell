@echo off
rem PC_BATCH 2026-12-09 \ eleph_riser (Claude2 EDGECAPS_V68 ELEPHANT RISER addendum: a walk-only wedge up the bay -> platform riser; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE (replaces 36i): switch on. Expect ROUTES standing 14 of 14, crouched 14 of 14 (LOCKED 0, STOPPED 0), RISER ok (standing arrived, 0 of 8 dead at the old stop; crouched the same), CAPS 56/56 + swapped 2/2, every other gate as 36i. Cloud: FAIL only on 'pillar/post walk-ins 1' (a set-down at the -x rear pillar that ADD1's own file gives too, NOTES_RISER b); the PC's 36i had 0.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 36j_eleph_bare_on -Script res://tests/v68/edgecaps/probe_eleph_68.gd -Headless -Extra "--fixed-fps 60" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_TOEWEDGE_V66=on;REACH_EDGECAPS_V68=on" -Grep "ELEDGE68" -TimeoutS 2400
