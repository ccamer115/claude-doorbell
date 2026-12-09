@echo off
rem EDGECAPS_V68 ELEPH_SYNC (Claude2, 9 Dec 2026): the Elephant files the cloud tested for FULL_ADD1 + ADD1_POST (36i PASS 55/55). Edit TREE below (or set it before calling). Read only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
rem expect 5 SAME after APPLY_ELEPH_SYNC.md, and HOOK present (needs Python 3; if absent run ADD5s 01n_hook_vehicle_apply.bat)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
python -I "%~dp0hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
