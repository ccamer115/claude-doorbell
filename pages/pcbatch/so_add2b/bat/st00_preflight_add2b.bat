@echo off
rem SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026: the E2's SHOT-ONLY drawn hull (switch shottri_v68) + VehFix.shot_exclusions() in every shot query (19 hook points, 14 files); on top of SHELLOPEN_V68 + ADD1 + ADD2 (hook v2 applied)). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: ADD2b's 9 tree files vs TREE (expect 3 DIFF + 6 MISSING before APPLY_ST_ADD2b.md, 9 SAME after), the files the rows need, the E2 collision file (69eb44ca), and the 19 hook points (before st01: 19 absent, 0 BAD; any BAD = stop, send logs)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_st.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
