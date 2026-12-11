@echo off
rem BULLTRACK_V68 v4 PC rows: no "axis must be normalized" errors from slopehug. Run from the patched source folder. Fiction: a video game.
rem Expected: all 4 print "BULLTRACK PASS" and the findstr count of "must be normalized" is 0 for each (v3 code: Rhino 39, Wolverine 1).
set GODOT=godot
set REACH_SURVIVAL_V67=off
set BT_MODE=on
set REACH_BULLTRACK_CONTROL=
for %%A in (scorpion rhino grizzly wolverine) do (
  set BT_ACTOR=%%A
  if "%%A"=="rhino" (set BT_STEP_INFO=1) else (set BT_STEP_INFO=)
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68bulltrack/bulltrack_gauge.gd > bt4_%%A_on.log 2>&1
)
findstr /B "BULLTRACK" bt4_*.log
findstr /C:"must be normalized" /M bt4_*.log && echo ^^^ THESE LOGS STILL HAVE THE ERROR (FAIL) || echo NO AXIS ERRORS (PASS)
