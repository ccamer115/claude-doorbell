@echo off
rem V70 WAVEMIX PC frame row (Costa 01:03Z 15 Dec: Bombardiers + Millipede transports in the survival endless wave). One command:
rem   set GODOT=path\to\Godot_v4.7.2.exe   then   tests\v70wavemix\PC_ROW_WAVEMIX.bat [N] [SECS]
rem N = the endless wave to ramp to (1 = the 20:00 cycle, 6 = 25:00; default 6). SECS = seconds timed past that wave's start (default 180).
rem Run from the game folder (v7 applied), windowed, the project's own renderer, Rim ON, nothing else running. Fiction: a video game.
rem Arms ABAB: wavemix_v70 ON (the new mix) / OFF (the old mix), the same start (REACH_SURVIVAL_START_S = 20:00 + (N-1) min - 5 s).
rem Each arm is tests/v67surv/probe_surv.gd --gate=peak: every frame timed (p50/p95/p99/worst ms, draw calls) + the SURV-PEAK MIX line
rem (peak Bombardiers / Millipedes out, troops landed by Millipede, Millipede launches held by the cap or ceiling, peak live soldiers, static memory MB
rem start/peak/end, video memory MB peak, node count peak). Result: logs\WAVEMIX_ROW\SUMMARY.txt (the SURV-PEAK lines of every arm).
rem PASS bar for turning it up: ON p95 <= 16.67 ms and draw calls <= 1,000 (the SURV-PEAK bar), ON - OFF p95 and memory deltas reported to Costa.
if "%GODOT%"=="" (echo set GODOT=path\to\godot.exe first & exit /b 1)
set N=%1
if "%N%"=="" set N=6
set SECS=%2
if "%SECS%"=="" set SECS=180
set /a START=1200+(%N%-1)*60-5
set OUT=logs\WAVEMIX_ROW
if not exist %OUT% mkdir %OUT%
set REACH_DESERTRIM_V67=on
set REACH_SURVIVAL_V67=on
set REACH_SURVIVAL_START_S=%START%
if exist %OUT%\SUMMARY.txt del %OUT%\SUMMARY.txt
for %%P in (1 2) do call :pass %%P
powershell -NoProfile -Command "Get-ChildItem %OUT%\*_pass*.txt | Sort-Object Name | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^SURV-PEAK','^SURV-CEILING' | ForEach-Object { $_.Line } }" > %OUT%\SUMMARY.txt
echo done: %OUT%\SUMMARY.txt
type %OUT%\SUMMARY.txt
exit /b 0
:pass
setlocal & set "REACH_WAVEMIX_V70=on" & call :run ON %1 & endlocal
setlocal & set "REACH_WAVEMIX_V70=off" & call :run OFF %1 & endlocal
exit /b 0
:run
echo == wavemix %1 pass %2 (wave %N%, start %START% s, %SECS% s)
"%GODOT%" --path . --script res://tests/v67surv/probe_surv.gd -- --gate=peak --secs=%SECS% > %OUT%\%1_pass%2.txt 2>&1
exit /b 0
