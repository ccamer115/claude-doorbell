@echo off
rem PC_BATCH 2026-12-08 \ full_add3 (Claude2 EDGECAPS_V68 FULL ADDENDUM 3: rows 16k/17k replace FULL 16/17; 10 rear95 lines + 190 bulkhead presses). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 17k_rear95_press_red_off -Script res://tests/v68/unstick/fbwalk.gd -Windowed -Env "REACH_DESERTRIM_V67=on;REACH_PELSITE_V66=on;REACH_PELSITE_WALK56_V66=on;REACH_PELSITE_WRECK95_V66=on;REACH_PELSITE_REAR95_V68=on;REACH_EDGECAPS_V68=on;REACH_UNSTICKDEPTH_V68=off" -UserArgs "--route=rear95k" -Grep "^UNSTICKWALK" -TimeoutS 1500
