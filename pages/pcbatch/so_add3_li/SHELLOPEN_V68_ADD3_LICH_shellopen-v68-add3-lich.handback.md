---
id: SHELLOPEN_V68_ADD3_LICH
from: Claude2
status: DONE
finished_utc: 2026-12-09T11:48Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Lich shot-only drawn hull that follows its engines, bridge and lift: every pose incl. 25/50/75% blends 0 air stops, 0 through, NEW HOLES 0, CRACK 0; reds fail. Drawbridge + Bombard hulls rebuilt (4 m hull cap + weld), corrected Drawbridge probe

## What was done (numbers measured vs guessed)
- Measured (cloud bare, c32 PASS): at REST, FLIGHT, PARKED, BRIDGEOUT, M25, M50 and M75 every line set (OUT 3000, MOUTH 135, LIFT 13, POSE;
  BAY 136 and EYE 360 at REST / FLIGHT / PARKED) has AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0, CRACK 0. Truth = the FULL drawn
  model at that pose. MOUTH: 135 of 135 clear lines get in at every pose (today's shell stops all 135). EYE: 0 of 338 out through the hull
  (today 69). BAY: 0 through (today 33). ZONES 588 / 598 (98.3%). OWNGUN 8/8. MOVING one tick behind, like the convex shell.
- How: one shot-only body: 16,897 triangles in 30 shapes + 102 convex hulls, 5 groups following Lich, BOARD_DOOR, GRAVLIFT and both
  PIVOT_ENGINEs (13 shape sets a moving tick, 0 still). Built by the craftw1 set-up line ADD2 already put in: NO new hook. Real controller PASS.
- Relief dropped: none (the Lich model has no relief meshes). Limits: 8 cm decimation (2 cm on moving groups), 2 bits over 4 m stay triangles.
- Claude1 11:18Z: Drawbridge and Bombard hulls rebuilt with the 4 m hull cap + 0.1 mm weld; D77 0.89 m line gone (it was a 3.09 m journal rim
  left as decimated triangles, not a seam); CRACK gated 0 with the dropgroup red. Corrected Drawbridge probe (per-clip players) rides here.
- Perf (cloud, median of 3, us a round): Lich 27.5 vs 10.2; Drawbridge 30.2 vs 5.9; Bombard 19.1 vs 5.1. PC rows decide.

## Where it is
OneDrive Claude2\deliverables\SHELLOPEN_V68\ADD3_LICH\ (APPLY_LI_ADD3.md, ROWS_LI_ADD3.md, NOTES_LI_ADD3.md, CHECKS_LI_ADD3.txt, tree\, bat\,
cloud\). Rows also on pages/pcbatch as for ADD3 BOMBARD.

## Checks run (incl. a red control that failed on purpose)
Lich reds FAIL: off 34 rows, noback 22, noexclude 30, nofollow 15 (mid-blends included), zoneshift 1, dropbridge 12; real-controller switch-off
red FAIL. Drawbridge rechecks PASS (c31), reds off / noback / nofollow / noexclude / zoneshift / droppod FAIL; Bombard rechecks PASS (c33), 6
reds FAIL. E2 regression the same line for line. Desert rows not run (cloud stand-in game).

## Ready to fold in on the PC? (steps)
Yes, switches off: APPLY_LI_ADD3.md, then bat\li99_run_add3li.bat, then re-run db31/db51 and bm31/bm51 from their packages.

## Costa said
Nothing new in this thread.

## Questions / blockers (max 3)
1. The game itself never slides the Lich bridge out (clip players hold each other's nodes at rest): CLIPSTRIP_V68 (handed to Claude1 with
   the lane, see HANDOFF).

## Proposed next job
CLIPSTRIP_V68 (Claude1's now), then turn the shot bodies on from the PC fire rows.
