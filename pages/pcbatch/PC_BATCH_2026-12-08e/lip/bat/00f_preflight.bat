@echo off
rem PC_BATCH 2026-12-08 \ 08e (Claude2 EDGECAPS_V68 08e: the LIP95 counter fix). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks 08e\tree against TREE (SAME / DIFF / MISSING)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
