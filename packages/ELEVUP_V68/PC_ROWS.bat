@echo off
rem ELEVUP_V68 PC rows (elevup_v68). Run from the PATCHED source folder (patch_elevup_v68.py applied). Fiction: a video game.
rem 13 rows, about 1 min each. Expected: every *_on log prints "ELEVUP PASS"; every red prints "ELEVUP FAIL".
rem Logic only (no timing): a quiet PC is not needed, but don't overlap with a timed run.
set GODOT=godot
set REACH_SURVIVAL_V67=off
set REACH_DROPIN_V67=on
set REACH_TANKCAM_V67=on
set REACH_BFCAM_V66=on
set REACH_HUDCENTRE_V66=off
for %%A in (scorpion rhino grizzly cobra elephant) do (
  set ELEVUP_ACTOR=%%A
  set REACH_ELEVUP_CONTROL=
  set ELEVUP_MODE=on
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68elevup/elevup_gauge.gd > eu_%%A_on.log 2>&1
  set ELEVUP_MODE=off
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68elevup/elevup_gauge.gd > eu_%%A_red_off.log 2>&1
)
set ELEVUP_ACTOR=scorpion
set ELEVUP_MODE=on
for %%C in (nocam nogun nolift) do (
  set REACH_ELEVUP_CONTROL=%%C
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68elevup/elevup_gauge.gd > eu_scorpion_red_%%C.log 2>&1
)
set REACH_ELEVUP_CONTROL=
findstr /B "EU- ELEVUP" eu_*.log
