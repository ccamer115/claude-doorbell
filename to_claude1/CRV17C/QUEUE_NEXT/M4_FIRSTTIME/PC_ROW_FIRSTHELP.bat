@echo off
rem V70 FIRSTHELP PC row (REFILL 23 M4). set GODOT=path\to\Godot_v4.7.2.exe; run from the game folder. Fiction: a video game.
rem 1) headless gauge, seconds: FIRSTHELP PASS (FH1-FH5); -- off: FAIL on all five.
rem 2) windowed walk on the PC (real art, real focus), ~3 min: the stills land in %%TEMP%%\m4; check by eye: B shop shows "VEHICLES AND CRAFT: press U", no crosshair over the shop,
rem    U requisition: CLOSE (Esc / U) bottom right not covered, no crosshair over the YES box; H line ends "B shop . U vehicles"; fps readout under the top-left tag.
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
"%GODOT%" --headless --path . -s res://tests/v70firsthelp/g_firsthelp.gd
"%GODOT%" --headless --path . -s res://tests/v70firsthelp/g_firsthelp.gd -- off
set "M4_REQONLY=1"
"%GODOT%" --path . -s res://tests/v70m4/walk_m4.gd -- --out=%TEMP%\m4
