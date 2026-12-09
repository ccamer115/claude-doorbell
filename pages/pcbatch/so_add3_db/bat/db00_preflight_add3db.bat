@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the 12 tree files vs TREE (expect 8 MISSING + 4 DIFF before APPLY_DB_ADD3.md, 12 SAME after), the files the rows need, the D77 collision file (2524f92a) and model (7fdb73af or 0f3f20c0: the same geometry), ADD2b's 19 hooks (expect 19 of 19 present, 0 BAD) and the ADD3 controller hook (before db01: absent, 0 BAD). Any BAD = stop, send logs.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_db.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --check
