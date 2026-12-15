@echo off
rem V70 GHOSTSTEP + GHOSTSHAKE PC rows (N7 row 9). set GODOT=path\to\Godot_v4.7.2.exe; run from the game folder (Git Bash for the pair). Fiction: a video game.
rem 1) headless gauges, seconds: GHOSTSTEP PASS (GS1-3) / GHOSTSHAKE PASS (GH1-4); -- off fails GS1 / GH1.
rem 2) real art pair on this PC (2 processes, ~6 min): bash tests/v70wmpair/wm_pair.sh pc 24745 -> WMP-VERDICT PASS; REACH_GHOSTSTEP_V70=off -> WMP-FLY FAIL.
rem 3) two machines (checklist row 9): PC host survival from the endless start, laptop joiner stands at the firebase: Bombardier shells arc in and burst on the laptop, its camera shakes near a burst.
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
"%GODOT%" --headless --path . -s res://tests/v70ghoststep/g_ghoststep.gd
"%GODOT%" --headless --path . -s res://tests/v70ghoststep/g_ghoststep.gd -- off
"%GODOT%" --headless --path . -s res://tests/v70ghostshake/g_ghostshake.gd
"%GODOT%" --headless --path . -s res://tests/v70ghostshake/g_ghostshake.gd -- off
