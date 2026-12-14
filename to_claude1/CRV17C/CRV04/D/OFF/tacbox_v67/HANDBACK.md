---
id: OFF backlog row 122 tacbox_v67
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:12Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# tacbox_v67 ON: a shell in flight no longer makes its tank a giant model on the tactical map (#117)

## What it changes
fps/v66/desert/tacmap3d.gd _visual_box (the size of a vehicle's map model): top-level children (a Bull/Scorpion shell in flight, a tracer) are skipped. Map drawing only. Diff: data flag true + swreg entry (default true, owner Claude2) + a new unit gauge.

## Measured
- New gauge tests/v70tacbox/ri_tacbox.gd (calls the REAL _visual_box on a stand-in vehicle with a top-level shell 300 m out): ON 5.0 m -> 5.0 m PASS (exit 0); red REACH_TACBOX_V67=off 5.0 m -> 303.0 m FAIL (exit 1). Same result with the data flag on (no env).
- The desert-row probe tests/v67s4_fix/probe_tacbox.gd hits its 500 s watchdog in the cloud rig (stays in its vehicle listing); logged, PC row optional (same command, expect S4FIX-TACBOX PASS).
- Golden dumps A/B (before = fec5a422, after = + diff): boot_world, damage_table, hit_table, wave_schedule IDENTICAL.
## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/tacbox_v67/: TACBOX_ON_on_main_fec5a422.diff (3 files; applies on bare fec5a422), PLAY_SAFE_tacbox.txt (set "REACH_TACBOX_V67=off"), logs/.
