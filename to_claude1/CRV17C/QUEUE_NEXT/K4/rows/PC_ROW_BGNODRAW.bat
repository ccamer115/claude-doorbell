@echo off
rem V70 BGNODRAW PC row (review MED loadfinish: effect draws after the lift). set GODOT=path\to\Godot_v4.7.2.exe, run from the game folder (v7c + this diff). Headless, seconds. Fiction: a video game.
rem PASS: BGNODRAW PASS (ND1-ND3); -- off: BGNODRAW FAIL on ND1 ND2; LOADFINISH RESULT PASS.
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
"%GODOT%" --headless --path . -s res://tests/v70bgnodraw/g_bgnodraw.gd
"%GODOT%" --headless --path . -s res://tests/v70bgnodraw/g_bgnodraw.gd -- off
"%GODOT%" --headless --path . -s res://tests/v70loadfinish/loadfinish.gd
rem Slow-PC look (laptop, windowed): force the stall lift and watch the first minute of play for effect meshes popping 2.5 m in front of the camera (ON: none).
