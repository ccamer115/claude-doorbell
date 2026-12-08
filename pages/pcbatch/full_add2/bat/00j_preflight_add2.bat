@echo off
rem PC_BATCH 2026-12-08 \ full_add2 (Claude2 EDGECAPS_V68 FULL ADDENDUM 2: rescue_r7 v3 back in the tree, E2 stand-in in_space). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full_add2\tree against TREE (after APPLY_ADD2.md expect 2 SAME)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
