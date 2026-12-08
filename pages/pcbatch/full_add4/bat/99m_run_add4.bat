@echo off
rem PC_BATCH 2026-12-08 \ full_add4 (Claude2 EDGECAPS_V68 FULL ADDENDUM 4). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the preflight, then 16k (green), 17k (red), 28 (Anvil green) and 29r (Anvil refusal red). Windowed desert, Rim ON, up to 25 min each. DRYRUN=1 prints only.
call "%~dp000m_preflight_add4.bat"
call "%~dp016k_rear95_press_on.bat"
call "%~dp017k_rear95_press_red_off.bat"
call "%~dp028_anvilc_on.bat"
call "%~dp029r_anvilc_red_refuse.bat"
