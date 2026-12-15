@echo off
rem V70 I4 PC row (REFILL 19 I4: dropoff_v70 + shellfeel_v70). set GODOT=path\to\Godot_v4.7.2.exe; run from the game folder (v7c + the I4 diff). Fiction: a video game.
rem Step 1 (headless, seconds): the gauge and both reds. PASS: I4 PASS; red=dropoff FAIL on DO1 DO3 DO4 DO5; red=shellfeel FAIL on SF1 SF3 SF4.
rem Step 2 (windowed, real art, ~5 min each): ON then OFF from 19:55 through 24:00 with the base on nolose. Read the I4SHELL / I4DROP / I4SQ lines:
rem   ON: Bombardier shells burst within ~15 m of their aim; Millipedes unload ~150 m out, drive off, "back to its pool"; the Millipede squads'
rem   range falls toward the 110 m front ring like the Spirit squads' (surv_w...). OFF: shells burst ~100+ m past the aim, Millipedes hold ~250 m out.
rem   Look: does the lob read (arc, burst, camera shake near you)? Do the Millipede squads walk in? Real-art exit spots on the Millipede sides?
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
set OUT=logs\I4_ROW
if not exist %OUT% mkdir %OUT%
"%GODOT%" --headless --path . -s res://tests/v70i4/g_i4.gd > %OUT%\gauge.txt 2>&1
"%GODOT%" --headless --path . -s res://tests/v70i4/g_i4.gd -- red=dropoff > %OUT%\red_dropoff.txt 2>&1
"%GODOT%" --headless --path . -s res://tests/v70i4/g_i4.gd -- red=shellfeel > %OUT%\red_shellfeel.txt 2>&1
set REACH_SURVEND_CONTROL=nolose
setlocal & "%GODOT%" --path . -s res://tests/v70i4/probe_i4.gd -- --secs=240 > %OUT%\ON.txt 2>&1 & endlocal
setlocal & set "REACH_DROPOFF_V70=off" & set "REACH_SHELLFEEL_V70=off" & "%GODOT%" --path . -s res://tests/v70i4/probe_i4.gd -- --secs=240 > %OUT%\OFF.txt 2>&1 & endlocal
powershell -NoProfile -Command "Get-ChildItem %OUT%\*.txt | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^I4' | ForEach-Object { $_.Line } }" > %OUT%\SUMMARY.txt
type %OUT%\SUMMARY.txt
