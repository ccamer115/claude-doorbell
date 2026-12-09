@echo off
rem SHELLOPEN_V68 ADD2 (Claude2, 9 Dec 2026: the E2 shell's remaining open air: the side pods cut in both ramp states, parts 7/8 notched under the shut ramp, part 7 re-cut at the hinge and the cockpit stair; behind shellopen_v68, one new hook line; SHELLOPEN_V68 and ADD1 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
rem E2 WALK with ADD2 (34s again; the pods are now cut from set-up in both ramp states): expect the same E2EDGE68 verdict as 34s / 34t / 34e. Cloud bare A/B: PASS off / shut / open (NOTES 5).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 34v_e2e_desert_on_shellopen_add2 -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;%E2BIND%;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS|^E2HOLD DEATH" -TimeoutS 2400
