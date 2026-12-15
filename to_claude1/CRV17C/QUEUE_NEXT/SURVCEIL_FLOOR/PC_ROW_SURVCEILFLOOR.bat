@echo off
rem V70 SURVCEILFLOOR PC row (review MED survceil soft-lock). set GODOT=path\to\Godot_v4.7.2.exe, run from the game folder (v7b + this diff). Headless, seconds. Fiction: a video game.
rem PASS: gauge SURVCEILFLOOR PASS (SF1-SF6), red (-- off) SURVCEILFLOOR FAIL on SF1 SF2 SF4, survadmit RESULT PASS.
if "%GODOT%"=="" (echo set GODOT first & exit /b 1)
"%GODOT%" --headless --path . -s res://tests/v70survceilfloor/g_survceilfloor.gd
"%GODOT%" --headless --path . -s res://tests/v70survceilfloor/g_survceilfloor.gd -- off
"%GODOT%" --headless --path . -s res://tests/v70survadmit/survadmit.gd | findstr /b "SURVADMIT"
