@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem PUT-BACK + RED: takes the controller hook out (expect "MATCHES master": controller.gd back to its sha before db01), runs db21 (expect FAIL: hook line false, not built), puts it back.
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --remove
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row db23_red_hook_out -Script res://tests/v68/shottri/probe_d77_realctl.gd -Headless -Extra "--fixed-fps 60" -UserArgs "want=built" -Env "REACH_SHOTTRI_PELICAN_V68=on" -Grep "^D77REAL" -TimeoutS 400
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --apply
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --check
