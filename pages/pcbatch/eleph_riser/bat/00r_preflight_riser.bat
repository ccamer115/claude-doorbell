@echo off
rem PC_BATCH 2026-12-09 \ eleph_riser (Claude2 EDGECAPS_V68 ELEPHANT RISER addendum: a walk-only wedge up the bay -> platform riser; every route must arrive). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the 2 tree files vs TREE (after APPLY_RISER.md: 2 SAME). Needs ELEPH_SYNC (or ADD1 + POST) in the tree first: the loader f5b764df and the hook line (00e).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
