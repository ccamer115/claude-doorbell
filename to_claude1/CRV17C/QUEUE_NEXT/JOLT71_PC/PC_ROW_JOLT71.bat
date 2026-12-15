@echo off
rem V70 JOLT71 PC re-run of row 7.1 (joltbody_v70 + goldenengine_v70; Costa wants Jolt ON). One command:
rem v2 (JOLT71-PC, 15 Dec, for PC HEAD 29f0868c / 40c89b29): row C now FIGHTS (--fight: the sides start 120 m apart; the old row's squads
rem started 2.5 km apart and walked ~150 m in 120 s, so nobody fired: shots 0, kills 0). C0 is its red. E = NATIVESTAMP, platform-aware.
rem   set GODOT=path\to\Godot_v4.7.2.exe   then   tests\v70joltbody\PC_ROW_JOLT71.bat [JOLTDIR]
rem JOLTDIR = the Jolt copy (default ..\..\..\Experiments\v63_jolt_copy\source, the one tools/v63/jolt/jolt_copy.sh makes). It is refreshed first
rem (git bash: bash tools/v63/jolt/jolt_copy.sh refresh). Run from the game folder (v7 applied), quiet PC, nothing else running. Fiction: a video game.
rem Rows (results in logs\JOLT71_ROW\SUMMARY.txt):
rem   A  joltbody gauge in the Jolt copy: JOLTBODY: PASS (exit 0); red REACH_JOLTBODY_V70=off: JOLTBODY: FAIL JB-STATIC
rem   B  goldenengine gauge: GOLDENENGINE: PASS; red REACH_GOLDENENGINE_V70=off: FAIL GE-JOLT,GE-SPLIT
rem   C0 the fight gauge: des_skirmish --fight 60 s: DESKIRMISH-FIGHT: PASS (shots > 0 and kills > 0);
rem      red --control=nofire (no gun leaves reload): DESKIRMISH-FIGHT: FAIL (shots 0)
rem   C  timing, headless des_skirmish --fight 100 soldiers 120 s seed 1, ABAB: Godot Physics / Jolt + joltbody ON / Jolt + joltbody OFF.
rem      Every C run must print DESKIRMISH-FIGHT: PASS (a run that did not fight is no timing).
rem      PASS: Jolt ON frame mean <= 1.05 x Godot mean; Jolt OFF should show a gap (the red). See EXPECT lines in the handback.
rem   E  NATIVESTAMP check (Windows: only the stamped .dll must be in bin\): NATIVESTAMP RESULT GREEN (an honest PC build not yet recorded:
rem      python -I tools\v70\nativestamp\native_stamp.py stamp . <lib> --add --builder pc bin\<lib>.windows.*.dll, then check again);
rem      red REACH_NATIVEPLAT_V70=off: RED "...linux...so missing" (the 15 Dec PC RED); selftest: SELFTEST GREEN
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
echo == C0 fight gauge
setlocal & set "GODOT_LOCK_MODE=exclusive" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=60 --seed=1 --fight > "%OUT%\C0_fight_on.txt" 2>&1 & endlocal
setlocal & set "GODOT_LOCK_MODE=exclusive" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=60 --seed=1 --fight --control=nofire > "%OUT%\C0_fight_nofire_red.txt" 2>&1 & endlocal
echo == C timing (ABAB)
for %%P in (1 2) do call :pass %%P
echo == D goldens
pushd "%J%"
python -I tests\golden\run_golden.py check > "%OUT%\D_jolt_check.txt" 2>&1
python -I tests\golden\run_golden.py self-test --tests flight_tape > "%OUT%\D_jolt_selftest.txt" 2>&1
popd
python -I tests\golden\run_golden.py check > "%OUT%\D_godot_check.txt" 2>&1
echo == E nativestamp
python -I tools\v70\nativestamp\native_stamp.py check . > "%OUT%\E_nativestamp.txt" 2>&1
setlocal & set "REACH_NATIVEPLAT_V70=off" & python -I tools\v70\nativestamp\native_stamp.py check . > "%OUT%\E_nativestamp_red.txt" 2>&1 & endlocal
python -I tools\v70\nativestamp\native_stamp.py selftest > "%OUT%\E_nativestamp_selftest.txt" 2>&1
powershell -NoProfile -Command "Get-ChildItem '%OUT%\*.txt' | Where-Object { $_.Name -ne 'SUMMARY.txt' } | Sort-Object Name | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^JOLTBODY:','^GOLDENENGINE:','^JOLTPROBE','DESKIRMISH perf','DESKIRMISH done','^DESKIRMISH-FIGHT','^NATIVESTAMP','^SELFTEST','^\[[a-z_]+\] ','^GOLDEN engine' | ForEach-Object { $_.Line } }" > "%OUT%\SUMMARY.txt"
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
setlocal & set "REACH_JOLTBODY_V70=%3" & set "GODOT_LOCK_MODE=exclusive" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=120 --seed=1 --perf --fight > "%OUT%\C_%1_pass%4.txt" 2>&1 & endlocal
popd
exit /b 0
