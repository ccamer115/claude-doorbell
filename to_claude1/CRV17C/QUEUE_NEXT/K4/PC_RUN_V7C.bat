@echo off
rem PC_RUN_V7C.bat (REFILL 21 K4, Claude2 cloud, 15 Dec 2026): every unattended v7c PC row in one run, cheapest first. Fiction: a video game.
rem Run from the game tree root of the PC tree with REVIEW_STACK_v6v7c_on_11273cdc.diff (a9510084) applied, on a quiet PC, nothing else running.
rem   PC_RUN_V7C.bat <path to Godot_v4.7.2 console exe> [FROM]      FROM = step number to start at (resume after a stop), default 1
rem Needs: Git Bash at C:\Program Files\Git\bin\bash.exe (CT2/CT3 and C20 use it), python on PATH (step 0 nativestamp; skipped with a note if missing).
rem One Godot at a time. Each step writes its own logs (see README.md); this file writes logs_v7c_run\<stamp>\SUMMARY.txt: step, exit code, start, end.
rem A step's exit code is that row's own verdict (0 = PASS) except where README.md says "read the RESULT lines". A FAIL never stops the run.
rem C20 runs WITHOUT -Apply: the 200 unlock stays a separate, deliberate step.
setlocal EnableExtensions
if "%~1"=="" (echo usage: PC_RUN_V7C.bat ^<godot console exe^> [FROM] & exit /b 2)
set "GODOT=%~1"
set FROM=%2
if "%FROM%"=="" set FROM=1
set "K4=%~dp0rows\"
set "GB=C:\Program Files\Git\bin\bash.exe"
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmm"') do set STAMP=%%t
set "OUT=logs_v7c_run\%STAMP%"
mkdir "%OUT%" 2>nul
set "SUM=%OUT%\SUMMARY.txt"
echo PC_RUN_V7C %STAMP% godot=%GODOT% from=%FROM% > "%SUM%"

rem ---- 0. DLL set check (crashtrail + I6 joinerai, CT1). Expected: NATIVESTAMP RESULT GREEN. RED = the swap was not done: the native rows below are void.
set "NS_RC=SKIPPED (no python)"
where python >nul 2>nul || goto :ns_done
python -I tools\v70\nativestamp\native_stamp.py check . > "%OUT%\00_nativestamp.txt" 2>&1
set NS_RC=%errorlevel%
rem P4 (15 Dec): was one line with %errorlevel% inside ( ), expanded before python ran, so it always said exit 0
:ns_done
echo 00 nativestamp exit %NS_RC% >> "%SUM%"

call :step 1  bgnodraw      "%K4%PC_ROW_BGNODRAW.bat"
call :step 2  survceilfloor "%K4%PC_ROW_SURVCEILFLOOR.bat"
call :step 3  ct3_crashguard "%GB%" -c "GODOT='%GODOT:\=/%' tests/v70crashtrail/run.sh"
call :step 4  ct2_winguard  "%GB%" -c "WINFAULT_EXE='%K4:\=/%win_fault.exe' tests/v70crashtrail/win_guard.sh arm"
call :step 5  gearspawn     "tests\v70gearspawn\PC_ROW_GEARSPAWN.bat" "%GODOT%"
call :step 6  gemini_3_5    "%K4%PC_ROW_GEMINI_3_5.bat" "%GODOT%"
call :step 7  bastion       "tests\v70bastseat\PC_BASTION_ROWS.bat"
call :step 8  flyinfog_c22  "%K4%FLYINFOG_AB.bat" -Godot "%GODOT%"
call :step 9  jolt71        "tests\v70joltbody\PC_ROW_JOLT71.bat"
call :step 10 wavemix       "tests\v70wavemix\PC_ROW_WAVEMIX.bat"
call :step 11 wavevar       "%K4%PC_ROW_WAVEVAR.bat"
call :step 12 c20_v2        "%K4%C20_SOLDIERCAP_V2.bat" -Godot "%GODOT%"
call :step 13 flightfeel_h4 "%K4%RUN_FLIGHTFEEL.bat" -Godot "%GODOT%"
echo DONE %date% %time% >> "%SUM%"
type "%SUM%"
exit /b 0

:step
if %1 LSS %FROM% (echo %1 %2 skipped [FROM=%FROM%] >> "%SUM%" & exit /b 0)
set "N=%1" & set "NAME=%2"
shift & shift
echo == step %N% %NAME% (%date% %time%)
set "T0=%time%"
call %1 %2 %3 %4 %5 %6 %7 > "%OUT%\%N%_%NAME%.txt" 2>&1
set RC=%errorlevel%
echo %N% %NAME% exit %RC% start %T0% end %time% >> "%SUM%"
exit /b 0
