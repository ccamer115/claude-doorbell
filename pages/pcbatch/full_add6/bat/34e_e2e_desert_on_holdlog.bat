@echo off
rem PC_BATCH 2026-12-09 \ full_add6 (Claude2 EDGECAPS_V68 FULL ADDENDUM 6: the E2HOLD walk-hold monitor in the E2 probe, proof row 34p, death camera A/B 34u, reds). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem 34d again with the hold monitor (on by default in desert mode): live survival, caps on. Read the E2HOLD lines: W (every walk: time, survival clock, health, deaths), STRETCH, DEATH, HURT, BLAST, CRAFT, the tag on every LOCKED line, E2HOLD LOCKS. If it locks as 34d, the tags say what held the body.
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 34e_e2e_desert_on_holdlog -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;%E2BIND%;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS|^E2HOLD DEATH" -TimeoutS 2400
