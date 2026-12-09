@echo off
rem SHELLOPEN_V68 ADD3 LICH (Claude2, 9 Dec 2026: the craftw1 Lich's SHOT-ONLY drawn hull, following its engines, boarding bridge and lift (switch shottri_lich_v68); + the Drawbridge and Bombard hulls rebuilt (closed bits up to 4 m as hulls, welded) and the corrected Drawbridge probe; on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE + ADD3 BOMBARD). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the 11 tree files vs TREE (expect 3 MISSING + 8 DIFF before APPLY_LI_ADD3.md, 11 SAME after), the files the rows need (ADD3 DRAWBRIDGE's and ADD3 BOMBARD's), the Lich collision file (762952a1) and model (2a380668), the set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure), and ADD2b's 19 hooks (expect 19 of 19 present, 0 BAD).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_li.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
