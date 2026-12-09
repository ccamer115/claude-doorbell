@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the hook line under aboard.gd's "ramp_open = want" (the ramp toggle). Checks first; BAD = no change. Safe to run twice. Keeps line endings. Writes hook_shellopen_v68.put_back.json (sha before/after). Undo: so54 shows it; hook_shellopen_v68.py "%TREE%" --remove
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --apply
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
