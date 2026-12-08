@echo off
rem PC_BATCH 2026-12-08 \ 08d item D (Claude2 L0; was 95d rows 18/19). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 19e_rescue_red_unstickoff -Script res://tests/v68/unstick/rescue_r7.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_UNSTICK_V61=off;REACH_UNSTICKDEPTH_V68=on;REACH_DESERTRIM_V67=on" -UserArgs "--scenario=merge02_reach" -Grep "^UNSTICKRESCUE" -TimeoutS 900
