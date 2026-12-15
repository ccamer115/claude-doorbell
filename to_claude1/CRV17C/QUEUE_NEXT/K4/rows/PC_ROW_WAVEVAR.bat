@echo off
rem V70 WAVEVAR PC row (REFILL 18 H1, Costa 01:03Z 15 Dec: "different vehicles, Wraith equivalents and troop transports"). One command:
rem   set GODOT=path\to\Godot_v4.7.2.exe   then   PC_ROW_WAVEVAR.bat [SECS]
rem Run from the game folder (v7 + wavevar applied), windowed, the project's own renderer, Rim ON, nothing else running. Fiction: a video game.
rem Step 1: the gauge + its red (headless, seconds): tests\v70wavevar\g_wavevar.gd (6 rows PASS) and -- off (SCHED/SAME/HARD FAIL = RED OK).
rem Step 2: arms ABAB wavevar_v70 ON / OFF, start 8:50 (530 s), SECS (default 540) of the fixed waves through 17:50, probe_surv.gd --gate=peak:
rem   every frame timed (p50/p95/p99/worst, draw calls) + SURV-PEAK MIX line, and the WAVEVAR / WAVEMIX LAUNCH lines.
rem PASS: ON has a WAVEVAR line at 9:00 12:00 13:30 15:00 17:00 (standard), OFF has none; ON p95 <= 16.67 ms and draw calls <= 1,000.
rem Result: logs\WAVEVAR_ROW\SUMMARY.txt
if "%GODOT%"=="" (echo set GODOT=path\to\godot.exe first & exit /b 1)
set SECS=%1
if "%SECS%"=="" set SECS=540
set OUT=logs\WAVEVAR_ROW
if not exist %OUT% mkdir %OUT%
"%GODOT%" --headless --path . --script res://tests/v70wavevar/g_wavevar.gd > %OUT%\gauge.txt 2>&1
"%GODOT%" --headless --path . --script res://tests/v70wavevar/g_wavevar.gd -- off > %OUT%\red.txt 2>&1
set REACH_DESERTRIM_V67=on
set REACH_SURVIVAL_V67=on
set REACH_SURVIVAL_START_S=530
for %%P in (1 2) do call :pass %%P
powershell -NoProfile -Command "Get-ChildItem %OUT%\*.txt -Exclude SUMMARY.txt | Sort-Object Name | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^WAVEVAR','RED','^SURV-PEAK','WAVEVAR ','WAVEMIX LAUNCH','SCRIPT ERROR' | ForEach-Object { $_.Line } }" > %OUT%\SUMMARY.txt
echo done: %OUT%\SUMMARY.txt
type %OUT%\SUMMARY.txt
exit /b 0
:pass
setlocal & set "REACH_WAVEVAR_V70=on" & call :run ON %1 & endlocal
setlocal & set "REACH_WAVEVAR_V70=off" & call :run OFF %1 & endlocal
exit /b 0
:run
echo == wavevar %1 pass %2 (start 530 s, %SECS% s)
"%GODOT%" --path . --script res://tests/v67surv/probe_surv.gd -- --gate=peak --secs=%SECS% > %OUT%\%1_pass%2.txt 2>&1
exit /b 0
