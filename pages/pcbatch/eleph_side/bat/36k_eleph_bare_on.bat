@echo off
rem PC_BATCH 2026-12-09 \ eleph_side (Claude2 EDGECAPS_V68 ELEPHANT SIDE addendum: the same walk-only wedge along the platform's two sides and bow end; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE (replaces 36j): switch on. Expect ROUTES standing 30 of 30, crouched 30 of 30 (LOCKED 0, STOPPED 0), RISER ok, SIDESTEPS ok (standing 16 of 16, 0 of 72 dead at the old stops; crouched the same), CAPS 63/63 + swapped 2/2, every other gate as 36j. ROWS_SIDE.md has the cloud's line.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 36k_eleph_bare_on -Script res://tests/v68/edgecaps/probe_eleph_68.gd -Headless -Extra "--fixed-fps 60" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_TOEWEDGE_V66=on;REACH_EDGECAPS_V68=on" -Grep "ELEDGE68" -TimeoutS 2400
