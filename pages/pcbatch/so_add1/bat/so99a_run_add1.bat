@echo off
rem SHELLOPEN_V68 ADD1 (Claude2, 9 Dec 2026: the side pods 22/23 cut to the drawn pods and the lowered ramp plate's shot collider, behind shellopen_v68; SHELLOPEN_V68 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the preflight (4 SAME, hook present), the bare rows so61-so65, the desert rows so66 / so67, the E2 walk 34t. DRYRUN=1 prints only.
call "%~dp0so00a_preflight_add1.bat"
call "%~dp0so61_bare_on.bat"
call "%~dp0so62_bare_red_off.bat"
call "%~dp0so63_bare_on_yaw45.bat"
call "%~dp0so64_bare_red_nopods.bat"
call "%~dp0so65_bare_red_noplate.bat"
call "%~dp0so66_desert_on.bat"
call "%~dp0so67_desert_red_off.bat"
call "%~dp034t_e2e_desert_on_shellopen_add1.bat"
type "%~dp0..\logs\batch_summary.txt"
