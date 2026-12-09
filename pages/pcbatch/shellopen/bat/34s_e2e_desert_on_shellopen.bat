@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
rem E2 WALK with the shell cut (Claude1: "re-run 34e/E2 walk rows"): ADD6's 34e row exactly, plus REACH_SHELLOPEN_V68=on (the parked E2's ramp is down, so the game's hook cuts the shell). Expect the same E2EDGE68 verdict as 34e (walking never meets the shell: aboard walkers pass it). Cloud bare A/B: identical (NOTES c).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 34s_e2e_desert_on_shellopen -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;%E2BIND%;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS|^E2HOLD DEATH" -TimeoutS 2400
