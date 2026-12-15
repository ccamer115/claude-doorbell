@echo off
rem BASTION PC ROWS (G21b Bastion driver seat job, Costa 15 Dec 02:04Z; refill 19 I3). Claude2 cloud, 15 Dec 2026. Fiction: a video game.
rem Every Bastion row the cloud could not close, in one run. Run from the game folder of the PC tree with the BASTION_SEAT diff applied
rem and the R6 art at assets\v70\bastion_r6\Bastion_LOD0.glb (sha ba10d715...). Set GODOT to the PC's Godot 4.7.2 exe first. One Godot at a time.
rem Rows (logs to logs\BASTION_PC\, send the folder back; the cloud thread reads them):
rem   G1-G4  the four new gauges ON (exit 0 = PASS) and their reds (env =off, want exit 1): bastview, bastgunner, bastramps, bastionr6
rem   R1     R6-FLOOR: the R6 picture's floors vs the GB3 walk floors on the real art (cloud: FAIL, 5,255 of 13,661 points over 2 cm, art above)
rem   B1-B3  tests\v70bastion parts drive / aa / nav (nav N3/N4 squad walk needs the Marine art: cloud had 0 Marines)
rem   F1     frame row, windowed, ABAB 60 s: Bastion at the helm crawling, arms R6 on/off and bastview on/off (Costa 02:08Z frame rule)
rem   X1     shutdown: does Godot exit cleanly after quit() with a Bastion in the game (the cloud aborts, exit 134, base too)
rem Godot's own exit code is printed per row; the verdict is the "RESULT" line in each log.
if "%GODOT%"=="" (echo set GODOT=path\to\godot.exe first & exit /b 1)
set OUT=logs\BASTION_PC
if not exist %OUT% mkdir %OUT%
set REACH_DESERTRIM_V67=on
for %%G in (bastview bastgunner bastramps bastionr6) do call :gauge %%G
setlocal & set "REACH_BASTVIEW_V70=off" & call :red bastview & endlocal
setlocal & set "REACH_BASTGUNNER_V70=off" & call :red bastgunner & endlocal
setlocal & set "REACH_BASTRAMPS_V70=off" & call :red bastramps & endlocal
setlocal & set "REACH_BASTIONR6_V70=off" & call :red bastionr6 & endlocal
echo == R1 r6floor
setlocal
set "BSEAT_PART=r6floor"
"%GODOT%" --headless --fixed-fps 60 --path . -s res://tests/v70bastseat/g_bastseat.gd > %OUT%\R1_r6floor.txt 2>&1
echo exit %errorlevel% >> %OUT%\R1_r6floor.txt
endlocal
for %%P in (drive aa nav) do call :part %%P
set PERF_NOVSYNC=1
for %%P in (1 2) do call :frames %%P
echo done: %OUT%\*.txt
exit /b 0
:gauge
echo == G %1 ON
"%GODOT%" --headless --fixed-fps 60 --path . -s res://tests/v70%1/g_%1.gd > %OUT%\G_%1_on.txt 2>&1
echo exit %errorlevel% >> %OUT%\G_%1_on.txt
exit /b 0
:red
echo == G %1 red
"%GODOT%" --headless --fixed-fps 60 --path . -s res://tests/v70%1/g_%1.gd > %OUT%\G_%1_red.txt 2>&1
echo exit %errorlevel% >> %OUT%\G_%1_red.txt
exit /b 0
:part
echo == B %1
setlocal
set "BASTION_PART=%1"
"%GODOT%" --headless --fixed-fps 60 --path . -s res://tests/v70bastion/g_bastion.gd > %OUT%\B_%1.txt 2>&1
echo exit %errorlevel% >> %OUT%\B_%1.txt
endlocal
exit /b 0
:frames
setlocal & set "REACH_BASTIONR6_V70=off" & call :perf A_r6off %1 & endlocal
setlocal & set "REACH_BASTIONR6_V70=on" & call :perf B_r6on %1 & endlocal
setlocal & set "REACH_BASTVIEW_V70=off" & call :perf C_viewoff %1 & endlocal
setlocal & set "REACH_BASTVIEW_V70=on" & call :perf D_viewon %1 & endlocal
exit /b 0
:perf
echo == F1 %1 pass %2
"%GODOT%" --rendering-driver opengl3 --path . -s res://tests/v70bastseat/perf_bast.gd -- --secs=60 > %OUT%\F1_%1_pass%2.txt 2>&1
echo exit %errorlevel% (X1: 0 = clean shutdown) >> %OUT%\F1_%1_pass%2.txt
exit /b 0
