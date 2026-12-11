@echo off
rem BULLTRACK_V68 v3 PC rows: treads hold still while paused. Run from the patched source folder. Fiction: a video game.
rem Expected: bt3_on prints "BT-PAUSE PASS" and "BULLTRACK PASS"; bt3_red_nopause prints "BT-PAUSE FAIL" and "BULLTRACK FAIL".
set GODOT=godot
set REACH_SURVIVAL_V67=off
set BT_ACTOR=scorpion
set BT_MODE=on
set REACH_BULLTRACK_CONTROL=
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt3_on.log 2>&1
set REACH_BULLTRACK_CONTROL=nopause
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt3_red_nopause.log 2>&1
set REACH_BULLTRACK_CONTROL=
findstr /B "BT-PAUSE BULLTRACK" bt3_on.log bt3_red_nopause.log
