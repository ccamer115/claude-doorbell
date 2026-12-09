@echo off
rem PC_BATCH 2026-12-09 \ full_add6 (Claude2 EDGECAPS_V68 FULL ADDENDUM 6: the E2HOLD walk-hold monitor in the E2 probe, proof row 34p, death camera A/B 34u, reds). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem the preflight, the bare rows (31e, red 32e), the hold red 41r, then the live rows 34e, 34u, 34p (up to 40 min each), then the preflight again (the vulture file back: 2 SAME). DRYRUN=1 prints only.
call "%~dp000o_preflight_add6.bat"
call "%~dp031e_e2e_bare_on_holdlog.bat"
call "%~dp032e_e2e_bare_red_off_holdlog.bat"
call "%~dp041r_e2e_desert_red_hold.bat"
call "%~dp034e_e2e_desert_on_holdlog.bat"
call "%~dp034u_e2e_desert_on_nodeathcam.bat"
call "%~dp034p_e2e_desert_noe2caps.bat"
call "%~dp000o_preflight_add6.bat"
