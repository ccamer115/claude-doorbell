@echo off
rem PC_BATCH 2026-12-09 \ full_add6 (Claude2 EDGECAPS_V68 FULL ADDENDUM 6: the E2HOLD walk-hold monitor in the E2 probe, proof row 34p, death camera A/B 34u, reds). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem 31d + the hold monitor (holdlog=on). Expect PASS as 31d; E2HOLD 0 game-hold stretches, E2HOLD LOCKS 0. Under 2 min.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 31e_e2e_bare_on_holdlog -Script res://tests/v68/edgecaps/probe_e2_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "mode=bare holdlog=on" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_VULFIX_V66=off;REACH_VULENGINES_V66=off;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS" -TimeoutS 900
