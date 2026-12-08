@echo off
rem PC_BATCH 2026-12-08 \ e2 (Claude2 EDGECAPS_V68 E2, the Trebuchet E2 interior). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem OPTIONAL: needs the V68 fold's Trebuchet E2 binding switch ON (set E2BIND=REACH_(that switch)=on first); without it the probe prints E2EDGE68: VOID
if not defined E2BIND set "E2BIND=REACH_E2BIND_NOT_SET=on"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 34_e2_desert_on -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;%E2BIND%;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68" -TimeoutS 1800
