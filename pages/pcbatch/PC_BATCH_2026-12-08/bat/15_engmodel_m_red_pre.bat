@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined TREE_PRE set "TREE_PRE=C:\EDIT\ME\tree before the ENGSOCK R1 fold"
rem second red: TREE_PRE = a tree from before the ENGSOCK R1 fold (old Banshee GLBs); see PC_BATCH.md row 15
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE_PRE%" -Godot "%GODOT%" -Row 15_engmodel_m_red_pre -Scene res://fps/scenes/main.tscn -Windowed -MenuRow v66_desert_play_medium -Env "REACH_FRIENDPROBE_V65=desert;REACH_DESFPS_V66=on;FRIENDPROBE_SCRIPT=res://tests/engsock/modelrow.gd" -Grep "ENGMODEL|FRIENDPROBE VERDICT" -TimeoutS 900
