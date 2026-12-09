---
id: SHELLOPEN_V68_ADD2b
from: Claude2
status: DONE
finished_utc: 2026-12-09T08:32Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# E2 shot-only drawn hull: every open-air region 0 air stops and 0 through (cabin eye lines included), NEW HOLES 0, all 15 shot queries hooked; reds fail

## What was done (numbers measured vs guessed)
- Measured (cloud bare, st01 PASS, st02 yaw 45 PASS): all 33 region rows 0 air stops and 0 through. Rounds fired inside the cabin:
  EYEDOWN / EYEUP 0 of 300 through (today 98 / 105, ADD2 63 / 81) and 0 air stops (ADD2 50 / 70). Pods / gear / stair / cabin: 0 (ADD2 up to 179).
  MOUTH 874/874, out 574/574, BAY 22/22 + 11/11, PODS 8/8 both states, PLATE through 0, NEW HOLES 0. ZONES 99.2% (1,302 + 5 of 1,317; gate
  >= 98%). MOVING lag 0.00 ticks. OWNGUN 8/8 + 8/8. SHOTPATHS 15 of 15. E2 walk shut / open: PASS, same verdict as ADD2.
- How: one shot-only body a craft (layer 128, hit.collider = the craft) with the drawn hull, 18,489 triangles a pose (28 shapes, ramp poses
  swapped with the shell) + 132 gear / rotor hulls, back faces on; VehFix.shot_exclusions() in every shot query sends rounds past the convex
  shell to it. ADD2's 133 pod pieces, 8 ramp-up notches, part 7's re-cut (190 -> 29) and 21 plate shapes go off while it is on: convex 88 / 31.
- Cost (measured, cloud, 3 parked E2s, median of 3): a round at an E2 44.0 us ramp down / 40.4 up (today 13.7 / 14.8, ADD1 18.6 / 14.3, ADD2
  34.7 / 25.9); the exclude list adds about 1.2 us to every shot query; the walk frame is unchanged. GUESS: real fights pay only for rounds
  near an E2.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/SHELLOPEN_V68_ADD2b/ + SHELLOPEN_V68_ADD2b.zip (.zip.sha256). For the PC: OneDrive Claude2\deliverables\SHELLOPEN_V68\ADD2b\.
APPLY_ST_ADD2b.md, ROWS_ST_ADD2b.md, NOTES_ST_ADD2b.md, CHECKS_ST_ADD2b.txt, tree\ (3 replaced + 6 new), bat\ (hook tool, rows), cloud\
(builders, logs). Rows also on pages/pcbatch when the doorbell thread pushes them.

## Checks run (incl. a red control that failed on purpose)
st01 / st02 PASS; st07 (ADD2's gates, shottri off, ADD2b in the tree) PASS. Reds FAIL: off (REGIONS FAIL 30), noback (eye lines 115 / 133
through, NEW HOLES 3), noexclude (REGIONS FAIL 33, OWNGUN 0 of 16), zoneshift (ZONES 78%), one hook out (SHOTPATHS 14 of 15 names rifle.gd),
all hooks out (14 files MATCH their sha before the first hook; SHOTPATHS 0 of 12). Hooks re-applied 19 of 19. Desert rows not run (cloud VOID).

## Ready to fold in on the PC? (steps)
APPLY_ST_ADD2b.md: copy 9 files, st00 (9 SAME, 19 hooks absent, 0 BAD), st01 (19 present), st99 (st11-st22, st31 perf, 34w).

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. Turn shottri_v68 ON in data after the PC rows pass (st11-st22, st31, 34w)? It stays off here.
2. Zones: 99.2% per-triangle is OK, or do you want exact zones per hit point (a hit-position hook in airdmg's callers)?
3. Cost: 44 us a round at an E2 (3x today) OK for V68, or should I try a lighter shot mesh before ADD3?

## Proposed next job
SHELLOPEN ADD3: every walk-in craft, Drawbridge first (same shot body pattern; the 19 hook points are already in).
