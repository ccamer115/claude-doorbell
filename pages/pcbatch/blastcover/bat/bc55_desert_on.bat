@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE (real game): desert, the REAL parked Vulture (E2 bound), REAL vitals, survival node, crew node and director. Expect PASS 5/5, 7/7; the ARM lines also print the craft's own hit points lost per blast (the hull still takes it; put back after each blast). VOID if no Vulture with a walk floor, or per path if the game lacks it. Not run in the cloud (no desert there).
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc55_desert_on -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_SURVIVAL_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;%E2BIND%;REACH_BLASTCOVER_V68=on" -Grep "^BLASTCOVER68" -TimeoutS 900
