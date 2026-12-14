# U9 replay row on PC main e7219965 (cloud, 14 Dec 2026, 20:52Z). Fiction: a video game.
Tree: fec5a422 + MAIN_fec5a422_to_cdd5b0f4.diff + MAIN_cdd5b0f4_to_e7219965.diff.gz (both clean). brainfixlag_v70 + tests/v70replay already in e7219965 (no diff needed).
Rig: Linux libs from this tree's native/ (reach_sight rebuilt for sightgate 1.2; reach_soldier/reach_ai unchanged since fec), real Rim v4 height, nav rebaked with e7's bake_nav.py (106 s), stand-in bodies as in ../HANDBACK.md.

| row | result |
|---|---|
| REPLAY gauge `python3 -I tests/v70replay/replay_gauge.py --secs=60` (3 at once + 2 load) | **PASS**: shas c67b74f558ca x3, kill lists same (46 kills), control seed 3 differs |
| RED `--control=off` (REACH_BRAINFIXLAG_V70=off) | **FAIL** as it must: 3 different shas, kill lists differ (38 kills), splits at ticks 21 and 3 |
| soldier_trace golden (lockstep, as run_golden runs it) ON vs off | byte-identical, 1d19eed82057 (same as on the stack) |

Note: the seed-2 track sha equals the stack run (c67b74f558ca): nothing between the stack and e7219965 changes this fight (same 46 kills, 25 nav-graph searches).
Owed on the PC (real art + Windows reach_soldier DLL): the same gauge row; no DLL rebuild needed for U9.
