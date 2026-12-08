@echo off
rem PC_BATCH 2026-12-08 \ full_add4 (Claude2 EDGECAPS_V68 FULL ADDENDUM 4: row 29r = row 28 + --redrefuse, a real Anvil cap refusal; CAPS must FAIL). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 29r_anvilc_red_refuse -Script res://tests/v68/edgecaps/probe_anvil68.gd -Windowed -Env "REACH_DESERTRIM_V67=on;REACH_ANVIL_SURVONLY=off;REACH_ANVIL_LAYOUT_V66=on;REACH_ANVILCOLL_V66=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_ANVILCOLLMERGE_V67=off;REACH_EDGECAPS_V68=on" -UserArgs "--redrefuse" -Grep "^ANVIL68" -TimeoutS 1500
