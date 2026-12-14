---
id: CRV04 A pair under load on main fec5a422 (README_REBASE_TASKS item 6)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (diagnosis; no code change)
finished_utc: 2026-12-14T14:19:37Z
machine: cloud (4 cores)
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# CPU load does not break CRV04 A. The respawnauth pair gauge breaks whenever the desert terrain loads, and passes 3/3 under full load when it doesn't.

## What was done (measured)
- The tree is fec5a422 (from the PC diff, gz sha checked) plus CRV04_A_NETAUTH_on_main_3b73c817.diff, which applies clean.
- Load means 4 busy-loop burners plus a background headless survival run on 4 cores (load average 5.4 to 7.3).

| row | condition | runs | result |
|---|---|---|---|
| respawnauth pair (tests/v70respawnauth/run_pair.sh) | load, desert height files present | 3 | FAIL 3/3 (CHEAT, REALFALL, HOSTKILL) |
| respawnauth pair | NO load, desert files present (fec, and also the old 3b73c817+A tree) | 2 | FAIL 2/2, same rows |
| respawnauth pair | load, desert height files absent (the A hand-back rig) | 3 | PASS 3/3 (104-117 s) |
| lanbind pair (tests/v70lanbind/run_pair.sh) | load | 3 | PASS 3/3 |
| cmdbudget gauge (wall-clock 60 Hz) | load | 3 | PASS 3/3 (bad=0, held 597) |

- Cause in the cloud: ri_respawnauth.gd builds its own floors (a 3 km box at y -0.5 and the base spot at (0, -50.5, 4)) and assumes there is no desert. When data/v66/desert/height_2m.r16 is present, the desert game node loads (440 desert_game_node lines in the join log versus 1). The joiner's body then dies thousands of metres out (for example "died at (-10223, 6544, 10222)"), and a respawn lands at the fall spot ("put me at y 499"), not the base. CHEAT then reads 2.5 m from the base instead of 749 m, and HOSTKILL never sees a respawn. This is deterministic and does not depend on load. A itself behaves the same in both arms: NANYAW_REFUSED, NANYAW_THEN_REAL and REPLAY are OK in every run.
- What the PC saw ("failed once under load") is not reproduced here. Every cloud run either always fails (desert) or always passes (no desert). Load moved nothing. My best guess for the PC: its run loaded the desert, or the joiner's first second of desert placement ran into the rig floors. The PC log of the failing run would settle it. Which rows failed there?

## Where it is
/mnt/project-files/CRV17C/CRV04/A/load_fec5a422/: ra_*.out (3 desert + load, 1 desert no load, 1 old tree, 3 no desert + load), ra_*_join_lines.txt, lb_*.out, cb_*.log.

## Checks run (incl. red)
- The A hand-back's own red (REACH_RESPAWNAUTH_V70=off fails CHEAT) was not re-run, because nothing in A changed.

## Ready to fold in on the PC?
- CRV04 A applies clean on fec5a422. The gauge needs a rig fix before it can be a cut gate on a machine with the desert. Proposed next step, test-only: the gauge sets the env that keeps the desert off for its demo, or it skips with "DESERT LOADED: rig invalid" instead of failing. I can make that change if wanted.

## Questions / blockers
- Can I get the PC's failing pair log (ra_join.log), or the failing row names?

## UPDATE 2026-12-14T14:26:39Z: rig fix shipped (coordinator 14:19Z go, PC rows 14:23Z)
- The PC's failing rows (CHEAT, REALFALL, HOSTKILL, with the desert height file present; CRV04A_PC_FAIL_ROWS.md) are the same three rows, under the same condition, that failed here. It is the same rig case.
- Fix (test-only, no game file, no switch): CRV04A_respawnauth_rigfix_on_fec5a422_plus_A.diff (sha256 starts 307e3b99; one file, tests/v70respawnauth/ri_respawnauth.gd; apply after CRV04 A).
  1. The gauge sets REACH_DESERTGAME_V66=off for both processes, unless the caller set it, so the desert game stays out of the rig.
  2. A guard: if a DesertGame node still loads, it prints "RESPAWNAUTH RIG INVALID" and exits 4, instead of failing rows.
- Runs on fec5a422+A with the desert height file present:
  - ON: PASS 3/3 (fix_1..3.out).
  - Red, run_pair.sh off: still FAILs (CHEAT, NANYAW_REFUSED, NANYAW_THEN_REAL, REPLAY; fix_red.out).
  - Guard red, REACH_DESERTGAME_V66=on: RIG INVALID, exit 4 (fix_guard.out).
