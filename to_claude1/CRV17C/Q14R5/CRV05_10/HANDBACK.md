---
id: CRV-05 risk 10 (replay control reports a false success)
from: Claude2
status: DONE
finished_utc: 2026-12-15T00:51Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud only)
---
# replayctl_v70 (ON): the replay gauge compares fights, not file headers; the planted seed-ignore that passed before now FAILs

## What was done (measured in the cloud, Linux, Godot 4.7.2, base 11273cdc + REVIEW_STACK v6)
The review was right. tests/v70replay/replay_rec.gd wrote a head line with the seed into the compared file, and replay_gauge.py hashed the whole file. So the different-seed control "differed" on the head alone.
Red first (seen failing before the fix): planted REACH_REPLAY_CONTROL=noseed (the recorder ignores --seed in the simulation, the head still names it). With the old compare (REACH_REPLAYCTL_V70=off) the gauge read **PASS**: a false success.
Fix replayctl_v70 (default ON, data/v70/replayctl.json, reader fps/v70/replayctl/replayctl.gd, env REACH_REPLAYCTL_V70=off):
- The recorder writes the head line beside the file (<out>.head.json), not in it.
- The gauge digests the fight records only (it skips any head line, so old files compare fairly too).
- The gauge needs exactly secs x 60 tick records in every run, so a file holding only metadata cannot pass. This check was seen failing during the build (it counted the final digest line: 1,801 vs 1,800, then fixed).

| arm (--secs=30, 3 runs at once + 2 load) | result |
|---|---|
| replayctl off + noseed plant | PASS (the false success, the red seen first) |
| replayctl ON + noseed plant | **FAIL**: control seed 3 DOES NOT DIFFER (fight sha 17112d9cfa0e for both seeds) |
| replayctl ON, clean | **PASS**: shas 17112d9cfa0e x3, 16 kills same, control differs |
| replayctl ON + brainfixlag off (U9 red) | **FAIL** as before: 3 different shas, kills differ |

## Where it is
/mnt/project-files/CRV17C/Q14R5/CRV05_10/
- CRV05_10_replayctl_v70_on_11273cdc_v6.diff (sha256 cab9f6114df63b7faef0a3b5d45f0aea7121f77b2aab297c7568d1da9006d708; applies clean on 11273cdc+v6). Files: fps/v70/replayctl/replayctl.gd(.uid), data/v70/replayctl.json, data/v70/swreg.json (+1 entry), tests/v70replay/replay_rec.gd, tests/v70replay/replay_gauge.py.
- PLAY_SAFE_add_CRV05_10.txt: set "REACH_REPLAYCTL_V70=off"
- logs/gauge_arms.txt (final arms), gauge_arms_first_pass.txt

## Checks run
- swreg GREEN (red: without the entry, "SWREG RED no entry: switch replayctl_v70").
- playsafe_gate on v6 bat + the new line: replayctl_v70 OK. Without the line it is listed MISSING. The gate stays RED on v6 for **hitfill_v70** only: no reader and no line. That is already in v6 and not part of this item.
- warnscan gate GREEN (0 new).
- Game untouched: nothing in the game reads the switch (test tooling only), so the goldens cannot move.

## Ready to fold in on the PC?
git apply the diff, add the PLAY_SAFE line. PC row: `python tests/v70replay/replay_gauge.py --secs=60` -> PASS; `REACH_REPLAY_CONTROL=noseed` -> FAIL.

## Questions / blockers
None. Note for the stack: the hitfill_v70 playsafe gap above.
