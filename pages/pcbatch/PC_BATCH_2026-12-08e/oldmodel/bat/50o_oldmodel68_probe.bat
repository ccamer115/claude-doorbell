@echo off
rem PC_BATCH 2026-12-08e \ oldmodel (Claude2 L0: OLDMODEL V68 put-back rows). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 50o_oldmodel68_probe -Script res://tests/v68/oldmodel/oldmodel_v68_probe.gd -Headless -Env "REACH_DESERTRIM_V67=on" -Grep "OLDMODEL68|\[PASS\]|\[FAIL\]|\[SKIP\]" -TimeoutS 300
