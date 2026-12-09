@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the ONE ADD3 hook line in fps/actors/dropship/controller.gd setup() (after vehsweep's clip node attach): shottri.gd attach(self). Nothing written if BAD. Safe to run twice. Keeps line endings. Writes hook_shottri_add3.put_back.json next to the tool (the sha before the hook). Undo: hook_shottri_add3.py "%TREE%" --remove
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --apply
python -I "%~dp0hook_shottri_add3.py" "%TREE%" --check
