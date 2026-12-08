@echo off
rem PC_BATCH 2026-12-08 \ full (Claude2 EDGECAPS_V68 FULL: every current EDGECAPS_V68 row in one place). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full\tree against TREE (SAME / DIFF / MISSING; after APPLY_FULL.md expect 19 SAME, or 18 SAME + edgecaps.json DIFF once the switch is ON) and the 4 hooks (needs Python 3)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
powershell -NoProfile -Command "if (Select-String -Path '%TREE%\fps\v66\desert\pelsite.gd' -SimpleMatch 'EDGECAPS_V68' -Quiet) { 'HOOK pelsite.gd present' } else { 'HOOK pelsite.gd ABSENT' }"
python "%~dp0..\tools\patch_anvil_edgecaps68.py" "%TREE%" --check
python "%~dp0..\tools\patch_aboard_edgecaps68.py" "%TREE%" --check
python "%~dp0..\tools\hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
