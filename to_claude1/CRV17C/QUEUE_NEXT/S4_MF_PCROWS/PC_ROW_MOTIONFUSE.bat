@echo off
rem V70 MOTIONFUSE PC rows MF1-MF3 (S4 motionfuse_v70, reach_soldier 0.6). Fiction: a video game. One command:
rem   set GODOT=path\to\Godot_v4.7.2_console.exe   then   tests\v70motionfuse\PC_ROW_MOTIONFUSE.bat DLLDIR
rem DLLDIR = the folder holding the two reach_soldier 0.6 Windows DLLs (S4_MOTIONPOSE\dll). Run from the game folder with the motionfuse diff applied,
rem quiet PC, nothing else running, Git Bash on PATH (MF2 uses tests/v70motionfuse/run.sh). Results: logs\MF_ROW\SUMMARY.txt
rem   MF1 copy the DLLs into bin\ (old pair kept in bin\_pre_motionfuse\), NATIVESTAMP check: reach_soldier GREEN (source 149460da8e52).
rem       If the PC rebuilds the DLLs itself: python -I tools\v70\nativestamp\native_stamp.py stamp . reach_soldier --add --builder pc bin\reach_soldier.windows.*.dll, then check.
rem   MF2 equality, 200 soldiers 60 s: MOTIONFUSE: PASS (digest ON = OFF, fused calls > 0); red REACH_MOTIONFUSE_CONTROL=drift: MOTIONFUSE: FAIL
rem   MF3 frame, des_skirmish --fight 200 soldiers 120 s seed 1, ABAB (on, off, on, off), exclusive hold. Every run must print DESKIRMISH-FIGHT: PASS
rem       and the same shots/kills in all four (motionfuse is bit for bit). PASS: ON frame mean <= OFF frame mean (both passes).
rem       Cloud proxy (15 Dec, 40 s, 172 alive): on 26.19 ms vs off 27.66 ms frame mean, sim_step 2.05 vs 2.72 ms/tick.
rem       Then goldens: run_golden check 6/6 PASS with motionfuse ON (expected SAME).
if "%GODOT%"=="" (echo set GODOT=path\to\godot_console.exe first & exit /b 1)
if "%~1"=="" (echo give the DLL folder: PC_ROW_MOTIONFUSE.bat path\to\S4_MOTIONPOSE\dll & exit /b 1)
set OUT=%CD%\logs\MF_ROW
if not exist "%OUT%" mkdir "%OUT%"
if exist "%OUT%\SUMMARY.txt" del "%OUT%\SUMMARY.txt"
echo == MF1 dlls + nativestamp
if not exist bin\_pre_motionfuse mkdir bin\_pre_motionfuse
copy /y bin\reach_soldier.windows.template_*.x86_64.dll bin\_pre_motionfuse\ > nul
copy /y "%~1\reach_soldier.windows.template_debug.x86_64.dll" bin\ > nul
copy /y "%~1\reach_soldier.windows.template_release.x86_64.dll" bin\ > nul
certutil -hashfile bin\reach_soldier.windows.template_debug.x86_64.dll SHA256 > "%OUT%\MF1_sha.txt"
certutil -hashfile bin\reach_soldier.windows.template_release.x86_64.dll SHA256 >> "%OUT%\MF1_sha.txt"
python -I tools\v70\nativestamp\native_stamp.py check . > "%OUT%\MF1_nativestamp.txt" 2>&1
echo == MF2 equality gauge (two 60 s runs, then the red)
bash tests/v70motionfuse/run.sh 200 60 > "%OUT%\MF2_gauge.txt" 2>&1
setlocal & set "REACH_MOTIONFUSE_CONTROL=drift" & bash tests/v70motionfuse/run.sh 200 60 > "%OUT%\MF2_red_drift.txt" 2>&1 & endlocal
echo == MF3 frame ABAB
for %%P in (1 2) do call :pass %%P
echo == MF3 goldens
python -I tests\golden\run_golden.py check > "%OUT%\MF3_golden.txt" 2>&1
powershell -NoProfile -Command "Get-ChildItem '%OUT%\*.txt' | Where-Object { $_.Name -ne 'SUMMARY.txt' } | Sort-Object Name | ForEach-Object { '== ' + $_.Name; Select-String -Path $_.FullName -Pattern '^NATIVESTAMP','^MOTIONFUSE','DESKIRMISH perf','DESKIRMISH done','^DESKIRMISH-FIGHT','^\[[a-z_]+\] ','^GOLDEN','SHA256 hash of','^[0-9a-f]{64}$' | ForEach-Object { $_.Line } }" > "%OUT%\SUMMARY.txt"
echo done: %OUT%\SUMMARY.txt
type "%OUT%\SUMMARY.txt"
exit /b 0
:pass
call :sk on %1
call :sk off %1
exit /b 0
:sk
setlocal & set "GODOT_LOCK_MODE=exclusive" & set "REACH_MOTIONFUSE_V70=%1" & "%GODOT%" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=200 --secs=120 --seed=1 --fight --perf > "%OUT%\MF3_%2_%1.txt" 2>&1 & endlocal
exit /b 0
