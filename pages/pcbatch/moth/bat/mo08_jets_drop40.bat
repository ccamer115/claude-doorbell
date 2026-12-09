@echo off
rem MOTH_V68 (Claude2, 9 Dec 2026: the Moth's flight fix + rename; apply first: APPLY_MOTH.md). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time. DRYRUN=1 prints only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE (game-wide, every stalling jet): the 40 m drop for the Sabre, Seraph, Longsword and the Moth. Expect PASS (each about 1.0 g; a long jet stops nose-down with its centre high: that counts as down).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row mo08_jets_drop40 -Script res://tests/v68moth/gauge_moth.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "--hz=60,30 --craft=banshee,sabre,seraph,longsword --arms=drop40" -Env "REACH_DESERTRIM_V67=on;REACH_BANSHEE_NOHANDOVER_V68=on;REACH_JETSTALL_NODOUBLE_V68=on;REACH_JETSTALL_ONEGEE_V68=on;REACH_JETSTALL_CRAFTSTALL_V68=on" -Grep "^MOTHFLY" -TimeoutS 1500
