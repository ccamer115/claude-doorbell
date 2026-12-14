---
id: OFF backlog tracer_r2
from: Claude2
status: DONE (ON)
finished_utc: 2026-12-14T15:33Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# tracer_r2 ON in data: the flag now says what the game already does (tracer_r3, ON, forces the round-2 path), and the r3-off fallback is round 2, not round 1

## What it changes
data/j50/aircraft_fx.json flags.tracer_r2 false -> true; swreg default true, owner Claude2. No code change.
Normal play: nothing. wfx01/streak/j50_fx.gd tracer_r2_on() already returns true whenever tracer_r3 is on (Costa approved r3, 6 Dec).
Only the REACH_J50_TRACER_R3=off arm changes: it falls back to round 2 (sharper tracer + smoke wisp, Costa 16:13Z 6 Dec pick) instead of round 1. The OLDMODEL put-back (force_pre_r3) still sets r2 off itself, so the old-model check is unchanged.

## Measured (tests/j50r2/probe_j50r2.gd, headless)
- REACH_J50_TRACER_R3=off, before the flip: NEEDLE FAIL (0.50 m round 1 body), WISP FAIL (0 segments) = round 1.
- REACH_J50_TRACER_R3=off, after: NEEDLE PASS 0.26 m, WISP PASS 70 segments, FENCE PASS; exit 0.
- Red REACH_J50_TRACER_R3=off REACH_J50_TRACER_R2=off: FAIL (round 1), exit 1.
- Data default (r3 on): the r2 probe's NEEDLE line reads FAIL because r3 draws its needle through j50_needle.gd, which this r2 probe doesn't read (WISP/FENCE PASS). Same before and after the flip. probe_j50r3 hits its watchdog in the cloud.
- Golden dumps A/B: boot_world, damage_table, hit_table, wave_schedule IDENTICAL.
- PLAY_SAFE line REACH_J50_TRACER_R2=off only bites with r3 off too (r3 wins).

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/tracer_r2/: TRACER_R2_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked after this thread's other 8 OFF diffs), PLAY_SAFE_tracer_r2.txt, logs/.
