# REVIEW_STACK v5 on PC main 9eafa8af (= e7219965 + v3 + v4 + PC items). Fiction: a video game.
Diff: REVIEW_STACK_v5_on_9eafa8af.diff (35 files, +809/-222; sha in SHA256.txt). `git apply --check` is clean on plain 9eafa8af.
Bat: PLAY_SAFE_9eafa8af_full.bat (217 switches in the gate). Versus v4 it adds CRASHPEER, SCRIPTRUN and DRBFAN (drbfan is new and ON in 9eafa8af, and had no line). It drops HOVERWEIGHT_V69 (dead after C6A) and 20 lines that no code reads (D5).

## Items (built on e7219965+v3+v4 in /root/re, then carried over as one delta)
| item | source sha8 | note |
|---|---|---|
| C6A v2 dead flags hovertrim/tiltsafe/hoverweight/tilefast | d76dba59 | 4 flags out, swreg drops, removed_flags rows |
| D8 crashpeer_v70 ON | 9b0c1f41 | reader moved to a static func (the PLAY_SAFE gate was RED); swreg by key + gauge/red |
| D6 riderlos run.sh red exits | efcb4869 | 0 = all reds bite, 1 = a red passed, 3 = blind |
| scriptrun_v70 ON | c680f788 | reader moved to fps/v70/scriptrun/scriptrun.gd (the gate scans fps/); TESTSKIP-OK reason on run.sh:11 |
| D5 batdead2 | 62c63f8d | readers ignore comments, plus a TESTONLY list; 19 dead names out of play_env.json; SURVIVAL_JOIN.bat rewritten (LF kept); hand-merged after C6A |
| PERSPATH launcher paths + gate | 67a7eb0e | tools only |
| cfgmigrate_v70 swreg gauge/red fields | - | g_savesafe 17/17, red C1-OLD/C1-FUTURE |
| C4/D2 g_riderlos set-up stop = 3, watchdog = 2 | b4c40510 | run.sh part already in via D6 |
| D1 c1rows runner | 585a593f | netquit files identical to v4's C1 |
| nativestamp v2 (per-name build set, --add) | 6896c8f9 | |
| docs/v70_switches.md + v70 headers | - | regenerated with the 9eafa8af bat |

## Not in v5 (reason)
- squadwatch_v70 REMOVE (Y6/squadwatch_REMOVE_on_main_9eafa8af.diff 86e380a7): it deletes code that is now on main, so it is held for Costa's OK. The switch stays ON and is harmless on the PC; its owner and Claude1 agree it has no honest red on the real rig.
- A8 bakclean (76 .bak/.orig) and C6B (4 files): deletes, held for Costa's OK.
- D4 soak result (~23:30Z): goes to v6.
- C2 walk59 ON: waits for the Wed 16 Dec PC GREEN.
- W6 ON rows: waiting on Tuesday's PC rows.
