@echo off
rem MOTH_V68 (Claude2, 9 Dec 2026: the Moth's flight fix + rename; apply first: APPLY_MOTH.md). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time. DRYRUN=1 prints only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem CHANGES the tree: copies MOTH's files in (APPLY_MOTH.md step 1), sha-checked; refuses if a game file is OTHER.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_mo.ps1" -Tree "%TREE%" -Mode apply
