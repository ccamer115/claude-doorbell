---
id: OFF backlog row 2 aggro_air_v66
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (ON)
finished_utc: 2026-12-14T14:48:53Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# aggro_air_v66 now ships ON. Normal play does not change, because amalair_v68 (ON) already makes the seated player a target.

## What was done (measured)
- aggro.gd air_on() = (aggro_v66 and aggro_air_v66) or amalair_v68. Since V68, amalair is "one path for the player in a craft is a target", and its data is ON. With amalair on, air_on() is already true and the aggro_air flag decides nothing. The flag only matters when amalair is turned off.
- The diff (sha256 starts db8e32a0; 3 files; applies clean on fec5a422):
  - data/v66/aggro.json: flag set to true, plus one comment sentence saying why it changes nothing while amalair is on, with the PLAY_SAFE line and the gauge.
  - New gauge tests/v66aggroair/run.sh and g_aggroair.gd, reading the real aggro.gd air_on():

| row | env | want | ON (data true) | red (data false) |
|---|---|---|---|---|
| 1 | none | on | PASS | PASS |
| 2 | REACH_AMALAIR_V68=off | on | PASS | FAIL |
| 3 | AMALAIR off + REACH_AGGRO_AIR_V66=off | off | PASS | PASS |

- The red was seen: with the data flag false, the gauge FAILs on row 2. Row 3 shows that the PLAY_SAFE line really turns it off.
- PLAY_SAFE line: `set "REACH_AGGRO_AIR_V66=off"` (PLAY_SAFE_line.txt).
- Goldens were not re-run, because the cloud CPU was busy with R2H. With the data defaults (amalair ON), air_on() returns the same true before and after, so every golden code path is the same. Note: tests/v66aggro/fold_gate_j96.gd's FOLD-OFF row ("every J-96 flag false") was already stale before this change: aggro_v66, aggro_squad_v66 and aibudget_rays_v66 are all true on fec5a422.

## Ready to fold in on the PC?
git apply aggro_air_v66_ON_on_main_fec5a422.diff; bash tests/v66aggroair/run.sh (expect PASS); add the PLAY_SAFE line.

## Alternative (not done)
- Remove the flag, so that air_on() = amalair.on() and the dead arm goes. That deletes code, so it waits for Costa's OK on fold batches.
