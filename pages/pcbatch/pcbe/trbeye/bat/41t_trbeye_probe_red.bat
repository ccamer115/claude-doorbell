@echo off
rem PC_BATCH 2026-12-08e \ trbeye (Claude2 L0: TRBEYE_V68 + TRBE2 PIT v2). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 41t_trbeye_probe_red -Script res://tests/trbe2_smoke/trbeye_probe.gd -Headless -Env "REACH_DESERTRIM_V67=on" -UserArgs "--expect-on=6.20" -Grep "^TRBEYE" -TimeoutS 300
