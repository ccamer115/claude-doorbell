@echo off
rem PC_BATCH 2026-12-08e \ trbeye (Claude2 L0: TRBEYE_V68 + TRBE2 PIT v2). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 05r_pit_red_trbeyeoff -Scene res://fps/scenes/main.tscn -Windowed -MenuRow v66_desert_play_medium -Env "REACH_DESERTRIM_V67=on;REACH_FRIENDPROBE_V65=desert;REACH_DESFPS_V66=on;FRIENDPROBE_TRBE2=on;REACH_FFX02_TREBUCHET_E2_V66=on;REACH_TRBEYE_V68=off;TRBE2_SHOTS=%~dp0..\logs\e2shots_05r" -Grep "TRBE2 (VERDICT|PIT)|FRIENDPROBE VERDICT" -TimeoutS 900
