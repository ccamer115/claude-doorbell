@echo off
rem SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026: the E2's SHOT-ONLY drawn hull (switch shottri_v68) + VehFix.shot_exclusions() in every shot query (19 hook points, 14 files); on top of SHELLOPEN_V68 + ADD1 + ADD2 (hook v2 applied)). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the 19 hook points (VehFix.shot_exclusions next to shot_mask(); 15 shot queries; airdmg zone_of + piece_local; craftw1 loader zone_of). ALL OR NOTHING: any BAD = no file written. Safe to run twice. Keeps line endings. Writes hook_shottri_v68.put_back.json next to the tool (each file's sha before the first hook). Undo: st19 shows it; hook_shottri_v68.py "%TREE%" --remove
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --apply
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
