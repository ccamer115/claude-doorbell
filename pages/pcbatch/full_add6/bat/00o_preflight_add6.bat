@echo off
rem PC_BATCH 2026-12-09 \ full_add6 (Claude2 EDGECAPS_V68 FULL ADDENDUM 6: the E2HOLD walk-hold monitor in the E2 probe, proof row 34p, death camera A/B 34u, reds). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full_add6\tree against TREE (after APPLY_ADD6.md expect 2 SAME: the probe and the ADD5 vulture_v68.json; run it again after 34p: the file must be back, SAME)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
