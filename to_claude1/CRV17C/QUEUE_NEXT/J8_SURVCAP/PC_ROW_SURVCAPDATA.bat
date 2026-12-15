@echo off
rem V70 SURVCAPDATA PC row (REFILL 20 J8). set GODOT=path\to\Godot_v4.7.2.exe; run from the game folder. Headless, seconds. Fiction: a video game.
rem PASS: SURVCAPDATA PASS (SCD1-SCD4); -- off: FAIL on SCD2 SCD4. A survival boot log shows no "SURVIVAL CAP:" line (the key is there).
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
"%GODOT%" --headless --path . -s res://tests/v70survcapdata/g_survcapdata.gd
"%GODOT%" --headless --path . -s res://tests/v70survcapdata/g_survcapdata.gd -- off
