@echo off
rem CREWFIX_V68 PC rows (Bull kill credit + rider fire + tank gunner). Run from the patched source folder, quiet PC. Fiction: a video game.
rem Row env only (do NOT use V68_PLAY.bat env: survival puts the motor-pool Bull away). Each row about 2 min; watchdog 600 s.
rem Want: cfx_on "CREWFIX PASS"; every other row "CREWFIX FAIL".
set GODOT=godot
set REACH_SURVIVAL_V67=off
set CFX_PART=
set REACH_CREWFIX_CONTROL=
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68crewfix/crewfix_gauge.gd > cfx_on.log 2>&1
set REACH_KILLCREDIT_V68=off
set REACH_RIDERFIRE_V68=off
set REACH_TANKGUNNER_V68=off
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68crewfix/crewfix_gauge.gd > cfx_red_off.log 2>&1
set REACH_KILLCREDIT_V68=
set REACH_RIDERFIRE_V68=
set REACH_TANKGUNNER_V68=
set CFX_PART=kill
set REACH_CREWFIX_CONTROL=nocredit
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68crewfix/crewfix_gauge.gd > cfx_red_nocredit.log 2>&1
set CFX_PART=ride
set REACH_CREWFIX_CONTROL=ownhull
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68crewfix/crewfix_gauge.gd > cfx_red_ownhull.log 2>&1
set CFX_PART=gun
set REACH_CREWFIX_CONTROL=drivermg
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68crewfix/crewfix_gauge.gd > cfx_red_drivermg.log 2>&1
set CFX_PART=
set REACH_CREWFIX_CONTROL=
findstr /R /C:"^CREWFIX PASS" /C:"^CREWFIX FAIL" cfx_*.log
