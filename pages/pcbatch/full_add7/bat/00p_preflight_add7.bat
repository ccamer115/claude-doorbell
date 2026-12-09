@echo off
rem PC_BATCH 2026-12-09 \ full_add7 (Claude2 EDGECAPS_V68 FULL ADDENDUM 7: the death gate in the E2 probe: walks while the player is dead or in the death camera are paused and walked again after the respawn; red --redcount). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full_add7\tree against TREE (after APPLY_ADD7.md expect 2 SAME: the ADD7 probe f0aa095f and the ADD5 vulture_v68.json cb514fd8)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
