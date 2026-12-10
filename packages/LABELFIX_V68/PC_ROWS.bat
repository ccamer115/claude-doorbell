@echo off
rem LABELFIX_V68 PC rows (5). Run from the patched source folder. Fiction: a video game. Each row: watchdog 600 s.
rem want: 1 PASS, 2 FAIL, 3 PASS, 4 FAIL, 5 FAIL
set G=godot
call ..\V68_PLAY_ENV.bat 2>nul
%G% --headless --script res://tests/v68labelfix/unit_labelfix.gd > lf1_unit_on.log 2>&1
set LABELFIX_CONTROL=nomove& %G% --headless --script res://tests/v68labelfix/unit_labelfix.gd > lf2_unit_red.log 2>&1& set LABELFIX_CONTROL=
set REACH_LABELFIX_V68=on& %G% --headless --script res://tests/v68labelfix/ri_labelfix.gd > lf3_game_on.log 2>&1
set REACH_LABELFIX_V68=off& %G% --headless --script res://tests/v68labelfix/ri_labelfix.gd > lf4_game_off_red.log 2>&1
set REACH_LABELFIX_V68=on& set LABELFIX_CONTROL=nomove& %G% --headless --script res://tests/v68labelfix/ri_labelfix.gd > lf5_game_red.log 2>&1
findstr /b "LABELFIX-UNIT PASS LABELFIX-UNIT FAIL LABELFIX-INGAME" lf*.log
