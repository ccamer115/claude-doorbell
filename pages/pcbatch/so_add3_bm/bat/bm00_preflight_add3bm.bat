@echo off
rem SHELLOPEN_V68 ADD3 BOMBARD (Claude2, 9 Dec 2026: the craftw1 Longsword's SHOT-ONLY drawn hull, following its ramp and bay doors (switch shottri_longsword_v68); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the 7 tree files vs TREE (expect 6 MISSING + 1 DIFF before APPLY_BM_ADD3.md, 7 SAME after), the files the rows need (ADD3 DRAWBRIDGE's shottri_node.gd and d77_fakecraft.gd with their shas), the Longsword collision file (3d666ac2) and model (420c11c0), the set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure), and ADD2b's 19 hooks (expect 19 of 19 present, 0 BAD).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_bm.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
