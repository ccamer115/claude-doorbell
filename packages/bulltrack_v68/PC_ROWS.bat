@echo off
rem BULLTRACK_V68 PC rows (logic gauge on the real desert; ~1.5 min each). Run from the patched source folder. Fiction: a video game.
rem Expected: BT_on prints "BULLTRACK PASS"; the three reds print "BULLTRACK FAIL".
set GODOT=godot
set REACH_SURVIVAL_V67=off
set BT_MODE=on
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt_on.log 2>&1
set BT_MODE=off
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt_red_off.log 2>&1
set BT_MODE=on
set REACH_BULLTRACK_CONTROL=frozen
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt_red_frozen.log 2>&1
set REACH_BULLTRACK_CONTROL=level
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt_red_level.log 2>&1
set REACH_BULLTRACK_CONTROL=
findstr /B "BT- BULLTRACK" bt_on.log bt_red_off.log bt_red_frozen.log bt_red_level.log
