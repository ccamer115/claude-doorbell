@echo off
rem BULLTRACK_V68 v2 PC rows: Rhino, Grizzly, Wolverine (arm + switch-off red each; Rhino also frozen + level reds). Run from the patched source folder. Fiction: a video game.
rem Expected: each *_on log prints "BULLTRACK PASS"; every red prints "BULLTRACK FAIL". The Rhino's BT-STEP is printed as INFO (it stops at the 0.9 m block with the switches off too).
set GODOT=godot
set REACH_SURVIVAL_V67=off
for %%A in (rhino grizzly wolverine) do (
  set BT_ACTOR=%%A
  if "%%A"=="rhino" (set BT_STEP_INFO=1) else (set BT_STEP_INFO=)
  set REACH_BULLTRACK_CONTROL=
  set BT_MODE=on
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt2_%%A_on.log 2>&1
  set BT_MODE=off
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt2_%%A_red_off.log 2>&1
)
set BT_ACTOR=rhino
set BT_STEP_INFO=1
set BT_MODE=on
set REACH_BULLTRACK_CONTROL=frozen
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt2_rhino_red_frozen.log 2>&1
set REACH_BULLTRACK_CONTROL=level
%GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt2_rhino_red_level.log 2>&1
set REACH_BULLTRACK_CONTROL=
findstr /B "BT- BULLTRACK" bt2_*.log
