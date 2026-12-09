@echo off
rem PC_BATCH 2026-12-09 \ full_add7 (Claude2 EDGECAPS_V68 FULL ADDENDUM 7: the death gate in the E2 probe: walks while the player is dead or in the death camera are paused and walked again after the respawn; red --redcount). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem OPTIONAL, only after BLASTCOVER_V68 bc00/bc01 are GOOD on this tree (HOOKS 4/4): 34f with REACH_BLASTCOVER_V68=on and REACH_BLASTCOVER_LOG=1 (one BLASTCOVER line per blast question; REACH_BLASTCOVER_CONTROL must be unset). Expect PASS; read which blasts were BLOCKED. Up to 40 min.
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 34fb_e2f_desert_on_blastcover -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;%E2BIND%;REACH_EDGECAPS_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_LOG=1" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS|^E2HOLD DEATH|^BLASTCOVER" -TimeoutS 2400
