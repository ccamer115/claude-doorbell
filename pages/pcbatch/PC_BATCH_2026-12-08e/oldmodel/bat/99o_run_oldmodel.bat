@echo off
rem PC_BATCH 2026-12-08e \ oldmodel (Claude2 L0: OLDMODEL V68 put-back rows). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem order: 00o check (after 01o_apply.bat), 50o probe (green), 51o probe red, 52o test_old_model (green; about 7-10 min), 53o its own red (--self-test-outside). DRYRUN=1 prints only.
call "%~dp000o_check.bat"
call "%~dp050o_oldmodel68_probe.bat"
call "%~dp051o_oldmodel68_probe_red.bat"
call "%~dp052o_test_old_model.bat"
call "%~dp053o_test_old_model_red.bat"
