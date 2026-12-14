@echo off
rem TERRAIN S1 + S2 (J-20261214-21 rockrange_v70, J-20261214-22 rockvar_v70) before/after frame timing, PC or laptop.
rem Run from the game folder with the patches applied (base cb14c736 + MON_5 + S1 + S2). Set GODOT to Godot 4.7.2 first. Rim ON. Fiction: a video game.
rem Arms, ABAB, 60 s each of tests/v66desert/perf_game.gd uncapped (PERF_NOVSYNC=1), the project's own renderer; every PERF line goes to the log.
rem   T0 rockrange off + rockvar off (= MON_5)   T1 rockrange on (S1)   T2 rockrange on + rockvar on (S1 + S2, as shipped)
rem rockvar changes no draw or triangle count (cloud count identical); its cost is load time (cloud: rock build +0.3-0.4 s), so T2 vs T1 = noise check.
rem Health first (tools\laptop_health.ps1 on the laptop). One Godot at a time.
if "%GODOT%"=="" (echo set GODOT=path\to\godot.exe first & exit /b 1)
set OUT=logs\TERRAIN_S1S2_TIMING
if not exist %OUT% mkdir %OUT%
set REACH_DESERTRIM_V67=on
set PERF_NOVSYNC=1
for %%P in (1 2) do call :pass %%P
echo done: %OUT%\*.txt  (median fps, process ms, draws, prims per arm)
exit /b 0
:pass
setlocal & set "REACH_ROCKRANGE_V70=off" & set "REACH_ROCKVAR_V70=off" & call :run T0 %1 & endlocal
setlocal & set "REACH_ROCKRANGE_V70=on" & set "REACH_ROCKVAR_V70=off" & call :run T1 %1 & endlocal
setlocal & set "REACH_ROCKRANGE_V70=on" & set "REACH_ROCKVAR_V70=on" & call :run T2 %1 & endlocal
exit /b 0
:run
echo == %1 pass %2
"%GODOT%" --path . --script res://tests/v66desert/perf_game.gd -- --secs=60 > %OUT%\%1_pass%2.txt 2>&1
exit /b 0
