@echo off
rem PC_BATCH 2026-12-09 \ full_add7 (Claude2 EDGECAPS_V68 FULL ADDENDUM 7: the death gate in the E2 probe: walks while the player is dead or in the death camera are paused and walked again after the respawn; red --redcount). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the preflight, the bare row 31f, the red 43k, the gate 42k, the live row 34f (up to 40 min each), 34fb only when WITH_BLASTCOVER=1 (bc00/bc01 GOOD first), then the preflight again. DRYRUN=1 prints only.
call "%~dp000p_preflight_add7.bat"
call "%~dp031f_e2f_bare_on.bat"
call "%~dp043k_e2f_desert_red_redcount.bat"
call "%~dp042k_e2f_desert_killat.bat"
call "%~dp034f_e2f_desert_on.bat"
if "%WITH_BLASTCOVER%"=="1" call "%~dp034fb_e2f_desert_on_blastcover.bat"
call "%~dp000p_preflight_add7.bat"
