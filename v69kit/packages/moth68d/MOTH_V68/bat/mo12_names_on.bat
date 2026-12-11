@echo off
rem MOTH_V68 (Claude2, 9 Dec 2026: the Moth's flight fix + rename; apply first: APPLY_MOTH.md). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time. DRYRUN=1 prints only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE (rename): the names probe, names on (data default). Expect MOTHNAMES: PASS (strings 8/8 clean, scene 0 show Banshee). Cloud: PASS.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row mo12_names_on -Script res://tests/v68moth/probe_moth_names.gd -Headless -Grep "^MOTHNAMES" -TimeoutS 400
