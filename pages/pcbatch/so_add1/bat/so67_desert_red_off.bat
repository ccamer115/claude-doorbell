@echo off
rem SHELLOPEN_V68 ADD1 (Claude2, 9 Dec 2026: the side pods 22/23 cut to the drawn pods and the lowered ramp plate's shot collider, behind shellopen_v68; SHELLOPEN_V68 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
rem RED (real game): switch off. Expect FAIL (PODS 0/8, PLATE DOWN through > 0).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row so67_desert_red_off -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;%E2BIND%;REACH_SHELLOPEN_V68=off" -Grep "^SHELLOPEN68" -TimeoutS 900
