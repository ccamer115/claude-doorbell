---
id: REFILL29 S3 (R4 cheap find: cpp.gd walk_in load() per soldier)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~08:20Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# walk_in() reads mammoth_floor.gd / bastion.gd once (PerfLoad) instead of 1-3 load() calls per soldier per tick: ~0.3 ms a tick saved at 200 soldiers (cloud), ~0.55 ms with a Mammoth floor

## What was done
- fps/v66/cpp/cpp.gd walk_in(): the Bastion GB3b Mammoth-floor hook did load("res://fps/v68/mammoth/mammoth_floor.gd") per soldier per tick (always), plus bastion.gd and a second mammoth_floor.gd load when a Mammoth floor is live.
- Now these go through PerfLoadV70.ld() (the same resource, kept). Same logic and the same answers.
- Switch: perfload_v70 (already ON, PLAY_SAFE line `REACH_PERFLOAD_V70=off` already in the bat; off = ld() is plain load()). No new switch and no new PLAY_SAFE line.

## Measured (cloud CPU, 200 stand-in soldiers x 60 ticks, 3 runs each; logs/)
| case | OFF (old) | ON | saved a tick |
| no Mammoth floor | 41.5-42.6 ms (1 run 86.9, noise) | 25.1-26.6 ms | ~0.27 ms |
| one Mammoth floor live | 75.7-84.4 ms | 41.8-51.4 ms | ~0.55 ms |
Real load() calls: 36,000 -> 2. A "tick" here = one walk_in per soldier. PC ms owed (C26).

## Where it is (CRV17C/QUEUE_NEXT/S3_WALKIN_PERFLOAD/)
- walkin_perfload_on_40c89b29.diff: cpp.gd + the gauge + the regenerated perfload.gd header.
- logs/, SHA256.txt.

## Checks run
- Gauge tests/v70walkin/g_walkin.gd PASS (LOADS 2 over 24,000 calls; SAME answers). The gauge uses the real Cpp.walk_in on floor-walk MAP soldiers, with and without a MammothFloor in live.
- Red `-- --control=off` (REACH_PERFLOAD_V70=off): FAIL LOADS (36,000).
- Gates on 40c89b29 + diff GREEN: swreg, hdr (after write), dupkeys, growscan, exledger, u5scan, deadcode, playsafe 283, PERFLOAD-SCAN, ticklint.
- Already RED on plain 40c89b29, not from this diff:
  - swdoc stale;
  - gaugecov norev_v70 BADGAUGE/BADRED;
  - warnscan 7 warnings in tests/v70farmarine, v70joltab, v70spacetick.

## PC rows owed
- C26 (info): the AIBUDGET 200 row, ON vs REACH_PERFLOAD_V70=off. Read the director soldier ms; expect -0.2 to -0.5 ms a tick (GUESS from the cloud numbers).

## Questions / blockers
None.
