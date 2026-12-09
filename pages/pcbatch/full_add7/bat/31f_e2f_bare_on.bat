@echo off
rem PC_BATCH 2026-12-09 \ full_add7 (Claude2 EDGECAPS_V68 FULL ADDENDUM 7: the death gate in the E2 probe: walks while the player is dead or in the death camera are paused and walked again after the respawn; red --redcount). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem 31e with the ADD7 probe (no deaths in the bare game: the gate has nothing to do). Expect PASS as 31e; "E2EDGE68 DEATHGATE: on; 0 walks paused". Under 2 min.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 31f_e2f_bare_on -Script res://tests/v68/edgecaps/probe_e2_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "mode=bare holdlog=on" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_VULFIX_V66=off;REACH_VULENGINES_V66=off;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS" -TimeoutS 900
