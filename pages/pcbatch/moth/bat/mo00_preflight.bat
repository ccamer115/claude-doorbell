@echo off
rem MOTH_V68 (Claude2, 9 Dec 2026: the Moth's flight fix + rename; apply first: APPLY_MOTH.md). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time. DRYRUN=1 prints only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the package's tree files vs TREE (DIFF/MISSING before APPLY step 1, SAME after), the 4 game files' state (MASTER / MOTH / OTHER), the files the rows need.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_mo.ps1" -Tree "%TREE%"
