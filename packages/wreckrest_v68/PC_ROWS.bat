@echo off
rem WRECKREST_V68 PC rows. Run from the patched source folder (vehsmoke_v68 v7.3 applied too). Fiction: a video game.
rem Expected: WR_off PASS, WR_on PASS, the two reds FAIL, VSM_on with wreckrest on PASS. Every row has the gauge's own 420 s watchdog; kill a row past 600 s.
set GODOT=godot
set REACH_SURVIVAL_V67=off
set WR_CONTROL=
set WR_MODE=off
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68wreckrest/wreckrest_gauge.gd > wr_off.log 2>&1
set WR_MODE=on
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68wreckrest/wreckrest_gauge.gd > wr_on.log 2>&1
for %%C in (slide nodrop) do (
  set WR_CONTROL=%%C
  call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68wreckrest/wreckrest_gauge.gd > wr_red_%%C.log 2>&1
)
set WR_CONTROL=
set WR_MODE=
rem every craft on the map, switch on (longer row): all hulls stand and rest
set WR_MODE=on
set WR_CRAFT=pelican,longsword,seraph,sabre,banshee,space_banshee,gigas,falcon,hawk,vulture,lich
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68wreckrest/wreckrest_gauge.gd > wr_on_all.log 2>&1
set WR_CRAFT=
set WR_MODE=
rem the aircraft smoke with the hull fix on: fire points still on the hull
set REACH_WRECKREST_V68=on
set VSM_MODE=on
call %GODOT% --headless --fixed-fps 60 --path . -s res://tests/v68vehsmoke/vehsmoke_more_gauge.gd > vsm_on_wreckrest.log 2>&1
set REACH_WRECKREST_V68=
set VSM_MODE=
findstr /B "WRECKREST VEHSMOKE" wr_*.log vsm_on_wreckrest.log
findstr /B /C:"WR " wr_on.log wr_off.log wr_on_all.log
