@echo off
rem V70 GEARSPAWN PC row (real desert height map + real Lance / Bombard art; the cloud ground is flat). Run from the game folder.
rem Usage: tests\v70gearspawn\PC_ROW_GEARSPAWN.bat <path to godot.exe>
rem Pass = three lines: free pads PASS, blocked pads PASS, red "RED OK". A "no level free spot" line means the real ground has no clear 500 m lane near the air pads (the craft then air-starts as before): send the log back.
setlocal
set "G=%~1"
if "%G%"=="" set "G=godot"
set "REACH_GEARSPAWN_V70="
"%G%" --headless --fixed-fps 60 --path . --script res://tests/v70gearspawn/g_gearspawn.gd > gearspawn_free.log 2>&1
"%G%" --headless --fixed-fps 60 --path . --script res://tests/v70gearspawn/g_gearspawn.gd -- --block > gearspawn_block.log 2>&1
set "REACH_GEARSPAWN_V70=off"
"%G%" --headless --fixed-fps 60 --path . --script res://tests/v70gearspawn/g_gearspawn.gd -- --block > gearspawn_red.log 2>&1
set "REACH_GEARSPAWN_V70="
powershell -NoProfile -Command "Select-String -Path gearspawn_free.log,gearspawn_block.log,gearspawn_red.log -Pattern '^GEARSPAWN:|  GS-' | ForEach-Object { $_.Filename + ': ' + $_.Line }"
endlocal
