@echo off
rem PC_BATCH 2026-12-08e \ trbeye (Claude2 L0; TRBE2 PIT v2 red as sent). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 05p_e2_pit_red_eye -Scene res://fps/scenes/main.tscn -Windowed -MenuRow v66_desert_play_medium -Env "REACH_DESERTRIM_V67=on;REACH_TRBEYE_V68=on;REACH_FRIENDPROBE_V65=desert;REACH_DESFPS_V66=on;FRIENDPROBE_TRBE2=on;TRBE2_PITRED=eye;REACH_FFX02_TREBUCHET_E2_V66=on;TRBE2_SHOTS=%~dp0..\logs\e2shots_red_eye" -Grep "TRBE2 (VERDICT|PIT)|FRIENDPROBE VERDICT" -TimeoutS 900
