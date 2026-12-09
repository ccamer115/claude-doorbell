@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the 4 hook lines (surv.gd bomb, crew_v58.gd shell, foefire_v58.gd plasma grenade, vehdmg_v58.gd vehicle explosion): each site's "if <distance test>:" line right above the player's damage call gains "and not ...blocked(...)". Checks all 4 first; if any is BAD nothing changes. Safe to run twice. Keeps line endings. Writes hook_blastcover_v68.put_back.json (sha before/after). Undo: bc57 does it and puts them back; by hand: the same tool with --remove.
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --apply
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --check
