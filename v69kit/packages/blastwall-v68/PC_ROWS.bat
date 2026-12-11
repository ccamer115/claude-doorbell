@echo off
rem BLASTWALL_V68 PC rows (no blast damage through walls, shield first). Run from the PATCHED source folder, quiet PC. Fiction: a video game.
rem Usage: PC_ROWS.bat <path to the V68 play bat, e.g. ..\PLAY.bat>   (its "set " lines are the base env, as the cloud rows used V68_PLAY.bat)
rem Each row about 1 min (cloud: 46 s headless); watchdog 600 s per row (kill + mark HUNG).
rem Want: bw_arm "BW-GAUGE: PASS"; bw_red_off, bw_red_nolos, bw_red_noshield "BW-GAUGE: FAIL ... RED OK".
setlocal
set GODOT=godot
set PLAYBAT=%~1
if "%PLAYBAT%"=="" set PLAYBAT=..\PLAY.bat
for /f "usebackq delims=" %%L in (`findstr /B /I /C:"set " "%PLAYBAT%"`) do %%L
set REACH_BLASTWALL_CONTROL=
set REACH_BLASTWALL_V68=on
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68blastwall/probe_blastwall.gd -- --gate=player > bw_arm.log 2>&1
set REACH_BLASTWALL_V68=off
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68blastwall/probe_blastwall.gd -- --gate=player > bw_red_off.log 2>&1
set REACH_BLASTWALL_V68=on
set REACH_BLASTWALL_CONTROL=nolos
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68blastwall/probe_blastwall.gd -- --gate=player > bw_red_nolos.log 2>&1
set REACH_BLASTWALL_CONTROL=noshield
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68blastwall/probe_blastwall.gd -- --gate=player > bw_red_noshield.log 2>&1
set REACH_BLASTWALL_CONTROL=
findstr /R /C:"^BW-GAUGE" bw_*.log
findstr /C:"  BW-" bw_arm.log
endlocal
