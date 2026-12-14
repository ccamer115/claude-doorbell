---
id: OFF backlog interpvis_v66
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:18Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# interpvis_v66 ON: when the desert is built under physics interpolation, it is hidden and shown once as the load screen lifts (J-110: 1,552 -> 841 draws on foot)

## What it changes
Inert in normal play: the gate needs physics interpolation, which only destick30_v66 or bfinterp_v66 turn on (both OFF in data on fec5a422). It acts the moment either is turned on, so turning bfinterp on no longer brings the ~700 extra draws back.
Diff: data flag true; swreg entry (default true, owner Claude2); desload.gd gate moved into a static interp_redraw_wanted(tree, world) helper (same expression) so the gauge calls the real gate; new gauge tests/v70interpvis/ri_interpvis.gd.

## Measured
- ri_interpvis ON: DEFAULT (interpolation off, data bfinterp/destick30 off) gate shut PASS; INTERP gate open PASS; REDRAW 2 visibility changes, ends visible PASS; exit 0.
- Red REACH_INTERPVIS_V66=off: INTERP gate shut -> FAIL, exit 1.
- Golden dumps A/B (fec5a422 tree vs + diff): boot_world, damage_table, hit_table, wave_schedule IDENTICAL.
- Not measured here: the draw-count drop itself needs a GPU. PC row (optional, only matters if bfinterp is ever turned on): perf walk on foot with REACH_BFINTERP_V66=on, REACH_INTERPVIS_V66=on vs off; J-110 numbers were 1,552 vs 841 draws.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/interpvis_v66/: INTERPVIS_ON_on_main_fec5a422.diff (applies on bare fec5a422, and stacked after this thread's netcap, enginehold, tacbox, beamlock removal, walkerfeet_nomerge retire and gearself diffs), PLAY_SAFE_interpvis.txt, logs/.
