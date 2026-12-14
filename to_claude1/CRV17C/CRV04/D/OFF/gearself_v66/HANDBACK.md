---
id: OFF backlog gearself_v66
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:15Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# gearself_v66 ON: a craft's gear rays no longer stand on the craft's own walk floors/ramps, so a hovering Pelican is not read as landed (#91 pkg_4)

## What it changes
fps/v66/pelmode/pelmode.gd gear_ex(): the dropship controller's support_count() gear rays exclude every CollisionObject3D under the craft, not only its hull RID. The world and other craft still count. Laptop 2 Dec pkg_3: 30 m up and still, the Pelican read landed / parked, so dropmode held its nacelles at HOVER.
Same diff fixes a bug that only showed with the switch ON: gear_ex called get_meta("pm_gear_ex", null), which prints an engine error ("does not have any 'meta' values with the key 'pm_gear_ex'") on every first call (1,957 error lines in a cloud probe run). Now has_meta first.
Diff: pelmode.gd (the get_meta line), data flag true, swreg entry (default true, owner Claude2), new gauge tests/v70gearself/ri_gearself.gd.

## Measured
- ri_gearself (REAL gear_ex + REAL recovery.gd ray, cast like support_count): ON: 30 m up the ray meets nothing (SELF PASS), 0.5 m over the world it meets the ground (GROUND PASS), exit 0, no pm_gear_ex errors. Red REACH_GEARSELF_V66=off: the ray meets the craft's own floor 30 m up (SELF FAIL), exit 1.
- Golden dumps A/B (fec5a422 vs + diff): boot_world, damage_table, hit_table, wave_schedule IDENTICAL.
- The in-game Pelican probe (tests/v66pelmode/probe_pelmode.gd) can't seat in the cloud rig ("Seat unavailable", both arms): PC row recommended (same command with REACH_GEARSELF_V66=on/off: the GEAR readout 30 m up shows support_count 0 ON).
## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/gearself_v66/: GEARSELF_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked after the other 5 OFF-backlog diffs of this thread), PLAY_SAFE_gearself.txt, logs/.
