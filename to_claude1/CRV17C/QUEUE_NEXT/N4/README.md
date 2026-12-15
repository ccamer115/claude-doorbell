# N4 (refill 24): 6-player LAN rehearsal script for the demo (v7c), PC-runnable, pass/fail JSON

Claude2 cloud, 15 Dec 2026. Tests only (no game file touched). Fiction: a video game.

## What it is
`tests/v70n4/` (diff `n4_rehearsal_tests_only_on_v6v7c_i6.diff`, sha 0a036c62, 3 new files; applies on any v7c tree, new files only):
- `n4_run.sh <label> [port] [KEY=VAL ...]` the runner (Git Bash on the PC, bash in the cloud). Starts the host and J1..J5 on 127.0.0.1 with
  the shipped `SURVIVAL_JOIN.bat` REACH_ lines, steps the script through files in `logs/n4_<label>/`, then runs the judge.
- `n4_role.gd` one player (N4_ROLE=host|J1..J5). Drives the real game doors: session roster/start, requisition `request()`, the survival
  clock, `session.stop()`, a fresh process joining again, the host's quit.
- `n4_judge.gd` turns the answers into `logs/n4_<label>/n4_result.json` (`verdict` PASS|FAIL + 10 rows). Exit code 0 = PASS.

## The script (each step waits for every player's answer)
| row | step |
|---|---|
| N4-JOINORDER | host loads; J1..J5 start one at a time, each after the host roster shows the one before; host arrival order must equal launch order |
| N4-START | host presses Start; all 5 joiners report they are in the started game |
| N4-BUY-HOST | host buys a craft (N4_HOST_ITEM, default falcon) and also has J1's buy |
| N4-BUY-COPIES | J1 buys N4_JOIN_ITEM (default scorpion) through its own requisition door (host makes it); every joiner draws both buys |
| N4-WAVE-HOST | survival clock jumps to 10 s before the first wave (N4_WAVE=real waits instead); a launch happens and Amalgam are alive |
| N4-WAVE-SEEN | every joiner draws the wave's Amalgam |
| N4-LEAVE | J5 leaves (session stop, exit 0); the host drops it from the roster |
| N4-REJOIN | a NEW process joins as J5 into the running game; host draws its body, it draws both vehicles and the wave |
| N4-HOSTQUIT | host closes the game; every joiner is told "the host closed the game", gets the hostlost panel, no false "joining again" |
| N4-EXIT | all 7 processes exited 0 by themselves (no crash, no hang, no watchdog) |

## Results (cloud, tree = 11273cdc + v6v7c a9510084 + I6 + L6, near-PC rig with baked nav and the joinerai .so)
- **t3: PASS 10/10**, whole run 7 min (06:31-06:38Z). Join 20 s apart; host roster order Host,J1..J5; falcon + scorpion copies on all 6;
  wave clock 0:03 -> 2:50, 3 launches, joiners drew Amalgam; J5 gone from the roster in 1.1 s, back in about 30 s with body;
  host quit: 5/5 joiners told in 1.0-1.4 s, hostlost panel shown, early_rejoins 0; exit codes all 0. `logs_t3/n4_result.json`.
- t1/t2 failed only on the script's own item ids (`warthog` is not on the survival menu; `warthog_troop` = "Dingo could not be made" on
  the cloud host: stand-in model without seats, cloud-only, same as R7). Fixed defaults to scorpion. Everything else passed in t1 and t2.
- Red (`REACH_NET_MAX_PLAYERS=4 REACH_HOSTLOST_V70=off`): see STATUS.md.

## Run it on the PC (Git Bash, from the v7c tree root)
```
GODOT="/c/path/to/Godot_v4.7.2-stable_win64_console.exe" bash tests/v70n4/n4_run.sh pc1 7790
```
`N4_WINDOWED=1` gives the host a window. Six instances on one PC need about 6-7 GB RAM. Result: `logs/n4_pc1/n4_result.json`, per-player logs
`logs/n4_pc1/<role>.txt`. Port must be free (default 7790). Use the PLAY_SAFE_11273cdc_v7c.bat env plus the I10 crashtrail+joinerai DLL set.
Reds: add `REACH_NET_MAX_PLAYERS=4` (JOINORDER/START fail) or `REACH_HOSTLOST_V70=off` (HOSTQUIT fails) after the port.
For a real multi-machine rehearsal, the same role script runs per machine (N4_ROLE + N4_DIR on a shared folder); the runner is single-machine.

## Notes
- The wave jump is a harness shortcut so the run is 7 min; `N4_WAVE=real` waits for 3:00 on the clock.
- Rejoined J5 drew 8 Amalgam vs 1 at the others' first sample: the others stop at the first one seen, not a difference in the game.
- PC rows owed: one green run + the two reds on the PC with real art (all three items on the menu).
