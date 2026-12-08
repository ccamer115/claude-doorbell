@echo off
rem PC_BATCH 2026-12-08 \ 95e (Claude2 EDGECAPS_V68 95e: the #95 bay-floor crease cylinders + LIP95 stop labels). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem runs the 95e rows in order: 00g preflight, 01g, 02g (desert, windowed, about 6 min each; 10 min cooldown between them as 08d/08e). DRYRUN=1 prints only.
call "%~dp000g_preflight.bat"
call "%~dp001g_lip95_on.bat"
if not "%DRYRUN%"=="1" timeout /t 600 /nobreak
call "%~dp002g_lip95_red_off.bat"
