@echo off
rem V70 JOLT71 PC re-run of row 7.1 (joltbody_v70 + goldenengine_v70; Costa wants Jolt ON). One command:
rem   set GODOT=path\to\Godot_v4.7.2.exe   then   tests\v70joltbody\PC_ROW_JOLT71.bat [JOLTDIR]
rem JOLTDIR = the Jolt copy (default ..\..\..\Experiments\v63_jolt_copy\source, the one tools/v63/jolt/jolt_copy.sh makes). It is refreshed first
rem (git bash: bash tools/v63/jolt/jolt_copy.sh refresh). Run from the game folder (v7 applied), quiet PC, nothing else running. Fiction: a video game.
rem Rows (results in logs\JOLT71_ROW\SUMMARY.txt):
rem   A  joltbody gauge in the Jolt copy: JOLTBODY: PASS (exit 0); red REACH_JOLTBODY_V70=off: JOLTBODY: FAIL JB-STATIC
rem   B  goldenengine gauge: GOLDENENGINE: PASS; red REACH_GOLDENENGINE_V70=off: FAIL GE-JOLT,GE-SPLIT
rem   C  timing, headless des_skirmish 100 soldiers 120 s seed 1 (row 7.1's run), ABAB: Godot Physics / Jolt + joltbody ON / Jolt + joltbody OFF.
rem      PASS: Jolt ON frame mean <= 1.05 x Godot mean (7.1 had 3.56 vs 2.88 ms); Jolt OFF should show the old gap (the red).
rem   D  goldens: Jolt copy check 6/6 PASS (flight_tape against tests\golden\data\jolt\, recorded in the cloud from a Jolt run; if the PC's Jolt dump
rem      differs, run "python -I tests\golden\run_golden.py record --tests flight_tape" in the Jolt copy, then check again) + self-test flight_tape
rem      SEEN RED; build tree (Godot Physics) check 6/6 PASS as before.
if "%GODOT%"=="" (echo set GODOT=path\to\godot.exe first & exit /b 1)
set J=%1
if "%J%"=="" set J=..\..\..\Experiments\v63_jolt_copy\source
set OUT=%CD%\logs\JOLT71_ROW
if not exist "%OUT%" mkdir "%OUT%"
if exist "%OUT%\SUMMARY.txt" del "%OUT%\SUMMARY.txt"
set GOLDEN_DIRECT=1
echo == 0 refresh the Jolt copy %J%
bash tools/v63/jolt/jolt_copy.sh refresh > "%OUT%\0_refresh.txt" 2>&1
bash tools/v63/jolt/jolt_copy.sh check >> "%OUT%\0_refresh.txt" 2>&1
echo == A joltbody gauge
pushd "%J%"
"%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v70joltbody/jb_gauge.gd > "%OUT%\A_jb_on.txt" 2>&1
setlocal & set "REACH_JOLTBODY_V70=off" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v70joltbody/jb_gauge.gd > "%OUT%\A_jb_off_red.txt" 2>&1 & endlocal
echo == B goldenengine gauge
python -I tests\v70goldenengine\ge_gauge.py > "%OUT%\B_ge_on.txt" 2>&1
setlocal & set "REACH_GOLDENENGINE_V70=off" & python -I tests\v70goldenengine\ge_gauge.py > "%OUT%\B_ge_off_red.txt" 2>&1 & endlocal
popd
echo == C timing (ABAB)
for %%P in (1 2) do call :pass %%P
echo == D goldens
pushd "%J%"
python -I tests\golden\run_golden.py check > "%OUT%\D_jolt_check.txt" 2>&1
python -I tests\golden\run_golden.py self-test --tests flight_tape > "%OUT%\D_jolt_selftest.txt" 2>&1
popd
python -I tests\golden\run_golden.py check > "%OUT%\D_godot_check.txt" 2>&1
powershell -NoProfile -Command "Get-ChildItem '%OUT%\*.txt' | Where-Object { $_.Name -ne 'SUMMARY.txt' } | Sort-Object Name | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^JOLTBODY:','^GOLDENENGINE:','^JOLTPROBE','DESKIRMISH perf','^\[[a-z_]+\] ','^GOLDEN engine' | ForEach-Object { $_.Line } }" > "%OUT%\SUMMARY.txt"
echo done: %OUT%\SUMMARY.txt
type "%OUT%\SUMMARY.txt"
exit /b 0
:pass
call :sk GODOT . on %1
call :sk JOLT_ON "%J%" on %1
call :sk JOLT_OFF "%J%" off %1
exit /b 0
:sk
echo == des_skirmish %1 pass %4
pushd %2
setlocal & set "REACH_JOLTBODY_V70=%3" & set "GODOT_LOCK_MODE=exclusive" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=120 --seed=1 --perf > "%OUT%\C_%1_pass%4.txt" 2>&1 & endlocal
popd
exit /b 0
