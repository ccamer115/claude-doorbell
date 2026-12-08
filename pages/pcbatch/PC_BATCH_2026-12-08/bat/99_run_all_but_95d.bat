@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem Runs every row except the 95d placeholders (01, 02) and m_red_pre (15), one after another, 10 min apart.
call "%~dp003_anvil_dump.bat"
timeout /t 600 /nobreak >nul
call "%~dp004_anvil_red_off.bat"
timeout /t 600 /nobreak >nul
call "%~dp005_e2_screens_look.bat"
timeout /t 600 /nobreak >nul
call "%~dp006_e2_screens_red_e2off.bat"
timeout /t 600 /nobreak >nul
call "%~dp007_trbscreens_gauge.bat"
timeout /t 600 /nobreak >nul
call "%~dp008_trbscreens_red_off.bat"
timeout /t 600 /nobreak >nul
call "%~dp009_diveA_on.bat"
timeout /t 600 /nobreak >nul
call "%~dp010_diveA_off.bat"
timeout /t 600 /nobreak >nul
call "%~dp011_handover_on.bat"
timeout /t 600 /nobreak >nul
call "%~dp012_handover_off.bat"
timeout /t 600 /nobreak >nul
call "%~dp013_engmodel_m_fold.bat"
timeout /t 600 /nobreak >nul
call "%~dp014_engmodel_m_red.bat"
timeout /t 600 /nobreak >nul
