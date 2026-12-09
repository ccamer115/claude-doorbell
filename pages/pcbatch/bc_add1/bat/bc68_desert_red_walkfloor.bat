@echo off
rem BLASTCOVER_V68 ADD1 (Claude2, 9 Dec 2026: walk-only pieces are never blast cover; the E2's shell counts only in shellopen_v68's drawn form, so these rows need SHELLOPEN_V68 + ADD1 applied and set REACH_SHELLOPEN_V68=on). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (real game): as bc67 with REACH_BLASTCOVER_CONTROL=walkfloor. Expect FAIL, WALK-ONLY HULL > 0, REPLAY34E lines name WalkFloorV66. Not run in the cloud.
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc68_desert_red_walkfloor -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_SURVIVAL_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;%E2BIND%;REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_LOG=1;REACH_BLASTCOVER_CONTROL=walkfloor" -Grep "^BLASTCOVER" -TimeoutS 900
