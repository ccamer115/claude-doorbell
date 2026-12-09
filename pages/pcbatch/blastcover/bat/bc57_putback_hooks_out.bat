@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem PUT-BACK: takes the 4 hook lines out (each file's sha must MATCH the one before bc01), runs the bare probe with the switch ON (expect FAIL, HOOKS 0/4, CLOSED 0/5), compares every blast's damage with bc52 (switch off; expect COMPARE SAME: the switch off = the game as it was), then puts the 4 hook lines back (HOOKS 4/4). Run bc52 first.
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --remove
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc57_putback_hooks_out -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Headless -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_BLASTCOVER_V68=on" -Grep "^BLASTCOVER68" -TimeoutS 600
python -I "%~dp0compare_arms.py" "%~dp0..\logs\bc52_bare_red_off.log" "%~dp0..\logs\bc57_putback_hooks_out.log"
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --apply
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --check
