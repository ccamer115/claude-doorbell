@echo off
rem PC_BATCH 2026-12-09 \ eleph_side (Claude2 EDGECAPS_V68 ELEPHANT SIDE addendum: the same walk-only wedge along the platform's two sides and bow end; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the 2 tree files vs TREE (after APPLY_SIDE.md: 2 SAME). Needs ELEPH_SYNC in the tree (the loader f5b764df and the hook line); replaces the RISER addendum's 2 files.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
