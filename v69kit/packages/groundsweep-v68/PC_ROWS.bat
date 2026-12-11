@echo off
rem GROUNDSWEEP_V68 PC rows (desert, headless). Run from the patched source folder. Fiction: a video game.
rem Expected: SL_on "SHIPLEFT PASS", SL_red_off "SHIPLEFT FAIL", RF_on "ROCKFIT PASS", RF_red_box + RF_red_off "ROCKFIT FAIL",
rem GS_0..2 "GSWEEP done ... undrawn 0 terr 0".
set GODOT=godot
set "REACH_SURVIVAL_V67=on"
set "REACH_DESERTRIM_V67=on"
set "REACH_RIDGEFIX_V68=on"
%GODOT% --headless --path . -s res://tests/v68groundsweep/shipleft.gd > gs_SL_on.log 2>&1
set "REACH_SHIPCOLL_V68=off"
%GODOT% --headless --path . -s res://tests/v68groundsweep/shipleft.gd > gs_SL_red_off.log 2>&1
set "REACH_SHIPCOLL_V68="
set RF_MODE=on
%GODOT% --headless --path . -s res://tests/v68rockfit/rockfit_gauge.gd > gs_RF_on.log 2>&1
set REACH_ROCKFIT_CONTROL=box
%GODOT% --headless --path . -s res://tests/v68rockfit/rockfit_gauge.gd > gs_RF_red_box.log 2>&1
set REACH_ROCKFIT_CONTROL=
set RF_MODE=off
%GODOT% --headless --path . -s res://tests/v68rockfit/rockfit_gauge.gd > gs_RF_red_off.log 2>&1
set RF_MODE=
set REACH_ROCKFIT_V68=
for %%B in (0 1 2) do (
  set GS_BAND=%%B/3
  %GODOT% --headless --path . -s res://tests/v68groundsweep/gsweep.gd > gs_GS_%%B.log 2>&1
)
findstr /B "SHIPLEFT ROCKFIT RF- GSWEEP.done GSWEEP.UNDRAWN" gs_SL_on.log gs_SL_red_off.log gs_RF_on.log gs_RF_red_box.log gs_RF_red_off.log gs_GS_0.log gs_GS_1.log gs_GS_2.log
rem ---- v1.3 citycoll_v68 rows (headless) ----
set GS_BOX=-1600,-3500,-1000,-3000
set "REACH_CITYCOLL_V68=on"
%GODOT% --headless --path . -s res://tests/v68groundsweep/gsweep.gd > gs_CC_on.log 2>&1
set "REACH_CITYCOLL_V68=off"
%GODOT% --headless --path . -s res://tests/v68groundsweep/gsweep.gd > gs_CC_red_off.log 2>&1
set "REACH_CITYCOLL_V68="
set GS_BOX=
findstr /B "GSWEEP.city_loose GSWEEP.done" gs_CC_on.log gs_CC_red_off.log
rem Expected: CC_on "GSWEEP city_loose 0", CC_red_off "GSWEEP city_loose 13" (cloud), GS_0..2 now also print city_loose 0.
rem ---- v1.4 rows (headless) ----
set "REACH_CITYCOLL_V68=on"
%GODOT% --headless --path . -s res://tests/v68citycoll/pitescape.gd > gs_PE_on.log 2>&1
set "REACH_CITYCOLL_CONTROL=nostair"
%GODOT% --headless --path . -s res://tests/v68citycoll/pitescape.gd > gs_PE_red_nostair.log 2>&1
set "REACH_CITYCOLL_CONTROL="
set "REACH_CITYCOLL_V68="
set "REACH_S4G_CONTROL=allbuildings"
set GS_BOX=-300,-300,300,300
set "REACH_TOWERCOLL_V68=on"
%GODOT% --headless --path . -s res://tests/v68groundsweep/gsweep.gd > gs_TC_on.log 2>&1
%GODOT% --headless --path . --script res://tests/v66desert/anvil_coll_gate.gd > gs_AG_on.log 2>&1
set "REACH_TOWERCOLL_V68=off"
%GODOT% --headless --path . -s res://tests/v68groundsweep/gsweep.gd > gs_TC_red_off.log 2>&1
set "REACH_TOWERCOLL_V68="
set GS_BOX=
set "REACH_S4G_CONTROL="
findstr /B "PITESCAPE GSWEEP.tower_loose GSWEEP.city_loose" gs_PE_on.log gs_PE_red_nostair.log gs_TC_on.log gs_TC_red_off.log gs_CC_on.log gs_CC_red_off.log
findstr /C:"PASS  " /C:"FAIL  " gs_AG_on.log
rem Expected: PE_on "PITESCAPE PASS", PE_red_nostair "PITESCAPE FAIL", TC_on "tower_loose 0", TC_red_off "tower_loose 3",
rem   AG_on COUNT/ARTBOX/VISUAL/ROUTE/SPAWN/PARK all PASS, CC_on "city_loose 0", CC_red_off "city_loose 13".
rem ---- v1.4 frame-time hold (RENDERED, quiet PC, after the usual load/Astra check; 3 x on/off alternating) ----
rem   set REACH_CITYCOLL_V68=on and REACH_TOWERCOLL_V68=on, then  %GODOT% --rendering-driver opengl3 --path . --script res://tests/v66desert/perf_game.gd -- --secs=60
rem   both =off, then the same. Fold into tonight's rockfit/shipcoll hold as one more arm; pass = within 1 %.
