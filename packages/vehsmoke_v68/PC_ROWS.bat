@echo off
rem VEHSMOKE_V68 PC rows. Run from the patched source folder. Fiction: a video game.
rem Expected: on PASS, off PASS, the five reds FAIL.
set GODOT=godot
set REACH_SURVIVAL_V67=off
set VS_CONTROL=
set VS_MODE=on
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68vehsmoke/vehsmoke_gauge.gd > vs_on.log 2>&1
set VS_MODE=off
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68vehsmoke/vehsmoke_gauge.gd > vs_off.log 2>&1
set VS_MODE=on
for %%C in (samey thick front noview fire25 pointfire) do (
  set VS_CONTROL=%%C
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68vehsmoke/vehsmoke_gauge.gd > vs_red_%%C.log 2>&1
)
set VS_CONTROL=
findstr /B "VEHSMOKE" vs_*.log
