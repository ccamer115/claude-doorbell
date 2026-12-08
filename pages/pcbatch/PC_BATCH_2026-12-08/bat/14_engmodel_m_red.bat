@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem red
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 14_engmodel_m_red -Scene res://fps/scenes/main.tscn -Windowed -MenuRow v66_desert_play_medium -Env "REACH_FRIENDPROBE_V65=desert;REACH_DESFPS_V66=on;FRIENDPROBE_SCRIPT=res://tests/engsock/modelrow.gd;ENGMODEL_PINS=res://tests/engsock/red_old_pinned.json" -Grep "ENGMODEL|FRIENDPROBE VERDICT" -TimeoutS 900
