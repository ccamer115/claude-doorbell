@echo off
rem CRV-05 Gemini items 3 + 5 PC rows (bombroof_v70, splashstarve_v70). Run from the game folder after the diffs are applied.
rem Usage: PC_ROW_GEMINI_3_5.bat <path to godot.exe>
rem Pass = 4 lines: BOMBROOF RESULT: PASS, BOMBROOF RED OK, SPLASHSTARVE RESULT: PASS, SPLASHSTARVE RED OK; then the survival peak row (with endless Dragonflies over the Firebase) ends SURV-PEAK: PASS with no SCRIPT ERROR naming bombroof, survnet or soldier_hits.
setlocal
set "G=%~1"
if "%G%"=="" set "G=godot"
"%G%" --headless --path . --script res://tests/v70bombroof/g_bombroof.gd > gem3.log 2>&1
"%G%" --headless --path . --script res://tests/v70bombroof/g_bombroof.gd -- off > gem3_red.log 2>&1
"%G%" --headless --path . --script res://tests/v70splashstarve/g_splashstarve.gd > gem5.log 2>&1
"%G%" --headless --path . --script res://tests/v70splashstarve/g_splashstarve.gd -- off > gem5_red.log 2>&1
set "REACH_SURVEND_CONTROL=nolose"
set "REACH_SURVIVAL_START_S=1195"
"%G%" --headless --fixed-fps 60 --path . --script res://tests/v67surv/probe_surv.gd -- --gate=peak --secs=150 > gem_peak.log 2>&1
set "REACH_SURVEND_CONTROL="
set "REACH_SURVIVAL_START_S="
powershell -NoProfile -Command "Select-String -Path gem3.log,gem3_red.log,gem5.log,gem5_red.log,gem_peak.log -Pattern 'RESULT|SURV-PEAK:|SCRIPT ERROR.*(bombroof|survnet|soldier_hits)' | ForEach-Object { $_.Filename + ': ' + $_.Line }"
endlocal
