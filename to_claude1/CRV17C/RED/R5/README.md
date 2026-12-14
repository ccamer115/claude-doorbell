# R5 x-netquit: LAN host crash at quit. CLOSED-already-landed (cloud re-proof on PC main 3b73c817; one PC row owed to count as done)
Fiction: a video game.

## Hand-back line
R5 x-netquit: **CLOSED-already-landed.** The fix the r7f/r7g bisect found (the net host's lambda parked in the static `director.gd net_shot_hook`, read after free when scripts unload) is on main since "crash fixes 1.1b" (12 Dec): `fps/systems/quit_clear.gd` (clears every known static Callable on root tree_exiting) + `fps/v67/net/boot.gd shutdown()` (clears net_shot_hook). Re-proved in the cloud on 3b73c817 with a new gauge and a red. Nothing to rebuild: r7f/r7g were bisect kits, superseded by 1.1b. PC row owed (the red list says x-netquit needs a PC re-run to count as done): see below.

## Measured (cloud, Linux, Godot 4.7.2 headless, tree = 8d973774 + 895bbfae + be98dcaf + cb14c736 + MAIN_cb14c736_to_3b73c817, placeholder art)
| arm | what | runs | exit codes | verdict |
|---|---|---|---|---|
| ON nojoin | LAN survival host up (SURVIVAL_JOIN.bat env), nobody joins, hold 10 s, quit | 3 | 0 0 0 | clean 3/3 |
| ON fight | same, host starts the match alone, hold 30 s, quit | 2 | 0 0 | clean 2/2 |
| RED (red_noclear.patch: quit_clear never hooks + boot.gd clear removed) | nojoin | 4 | 134 x4 ("corrupted size vs. prev_size in fastbins", "double free or corruption") | crashes 4/4 = **red bites** |
Logs: logs/ (NQ lines; at tree_exiting the hook is empty in ON, still set in RED).

## Switch
None added. The fix is already on main unswitched; an off switch would only bring the crash back. No PLAY_SAFE line.

## Files
- `netquit_gauge_on_main_3b73c817.diff`: test-only (tests/v70netquit/nq.gd, nq.sh, red_noclear.patch). Touches no game file.

## PC row owed (5 min, quiet PC not needed)
In the 3b73c817 tree with the diff applied, set the SURVIVAL_JOIN.bat env lines plus `REACH_NET_V67=host`, then run 3 times:
`Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/v70netquit/nq.gd` → every exit code 0 and an `NQ quitting` line = PASS. Red: `git apply tests/v70netquit/red_noclear.patch` on a scratch copy → exit -1073741819 (0xC0000005) expected. Put back with `git apply -R`.
