@echo off
rem PC_BATCH 2026-12-08 \ full_add5 (Claude2 EDGECAPS_V68 FULL ADDENDUM 5: the Trebuchet E2 cockpit deck shelf edges + JAMB34C probe; the Elephant vehicle hook tool). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the preflight, then the E2 rows (31d-35d, reds 38r/39r) and the Elephant rows 36i/37i (ADD1's bats; run 01n first if 00n says HOOK absent). Desert rows windowed, up to 40 min each. DRYRUN=1 prints only.
call "%~dp000n_preflight_add5.bat"
call "%~dp031d_e2d_bare_on.bat"
call "%~dp032d_e2d_bare_red_off.bat"
call "%~dp033d_e2d_bare_on_yaw45.bat"
call "%~dp038r_e2d_bare_red_jamb.bat"
call "%~dp034d_e2d_desert_on.bat"
call "%~dp035d_e2d_desert_red_off.bat"
call "%~dp039r_e2d_desert_red_jamb.bat"
call "%~dp036i_eleph_bare_on.bat"
call "%~dp037i_eleph_bare_red_off.bat"
