@echo off
rem MOTH_V68 (Claude2, 9 Dec 2026: the Moth's flight fix + rename; apply first: APPLY_MOTH.md). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time. DRYRUN=1 prints only.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: the MOTH_IN master names_v1.json put back for this row only (CHANGES the tree, then restores it and checks the sha). Expect MOTHNAMES: FAIL (3 SPACE_BANSHEE leaks) and 'RESTORED sha ok'. Cloud: FAIL, 3 leaks.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0names_putback_row.ps1" -Tree "%TREE%" -Godot "%GODOT%"
