@echo off
rem PC_BATCH 2026-12-08 \ e2b (Claude2 EDGECAPS_V68 e2b, the Trebuchet E2 interior after the PC row 34 lock). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks e2b\tree against TREE (SAME / DIFF / MISSING): after APPLY_E2b.md step 2, expect 2 SAME
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
