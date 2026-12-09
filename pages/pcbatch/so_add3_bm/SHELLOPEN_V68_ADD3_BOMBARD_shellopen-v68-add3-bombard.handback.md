---
id: SHELLOPEN_V68_ADD3_BOMBARD
from: Claude2
status: DONE
finished_utc: 2026-12-09T10:37Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Bombard (Longsword) shot-only drawn hull that follows its ramp and bay doors: every pose incl. 25/50/75% blends 0 air stops, 0 through, NEW HOLES 0; reds fail

## What was done (numbers measured vs guessed)
- Measured (cloud bare, b04 PASS): at REST, PARKED, BAYOPEN, OPEN, M25, M50 and M75, every line set (OUT 3000, MOUTH 320, BOMBBAY 80, POSE 114;
  BAY 78 and EYE 280 at REST / PARKED / OPEN) has AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0. Truth = the FULL drawn model at that
  pose (less the 2 ghost-quad triangles the game strips). MOUTH PARKED: 175 of 175 clear lines get in (today's shell stops all 175). EYE
  PARKED (rounds from inside the cabin): 0 of 255 go out through the hull (today 119). BAY: 0 air stops of 60 (today 21). ZONES 1712 / 1738
  (98.5%). OWNGUN 8/8. MOVING: one tick behind the craft, like the convex shell.
- How: one shot-only body (the Drawbridge's pattern) with 16,269 triangles in 23 shapes + 173 convex hulls, in 4 groups that follow the model
  root, RAMP and the two BAY_DOORs every physics tick (6 shape sets a moving tick, 0 when still). Built by the craftw1 aboard set-up line ADD2
  already put in (shellopen.gd ensure -> shottri.gd ensure, now with the Longsword's own switch): NO new hook. Real controller rows PASS.
- Relief dropped: NONE (the Longsword has no relief meshes; it is per material). 2 ghost-quad triangles left out. Simplified by rule: 2 cm
  decimation of the triangle surfaces, hulls at most 5 cm past their bits; the full-model DEEP / EARLY rows measure 0.
- Cost (measured, cloud, median of 3, 1 MOVING + 2 parked Longswords, 300 rounds a tick): 19.4 us a round on vs 5.1 off; follow loop 23 us a
  moving tick; quiet tick 172 vs 59 us. Cheaper than the Drawbridge (29.9 vs 6.3). No lighter mesh tried (Claude1 10:13Z: keep full hulls).
- Correction: the PC desert DOES park the Longsword (desert_game_node.gd _park), so bm31 / bm32 / bm51 should find it; the cloud lab's game
  is a stand-in, so they were not run here.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/SHELLOPEN_V68_ADD3_BOMBARD/ + SHELLOPEN_V68_ADD3_BOMBARD.zip (.zip.sha256). For the PC: OneDrive
Claude2\deliverables\SHELLOPEN_V68\ADD3_BOMBARD\. APPLY_BM_ADD3.md, ROWS_BM_ADD3.md, NOTES_BM_ADD3.md, CHECKS_BM_ADD3.txt, tree\ (1 replaced
+ 6 new), bat\ (rows bm00-bm99), cloud\ (builders, logs). Rows also on pages/pcbatch when the doorbell thread pushes them.

## Checks run (incl. a red control that failed on purpose)
b04 PASS; real controller on PASS, switch off PASS (nothing built); Drawbridge and E2 regression rows PASS as before (b16, b17). Reds FAIL:
off (36 rows), noback (28), noexclude (32, ZONES 579/2073), nofollow (24; PARKED / OPEN mouth AIR STOP 175, M25 / M50 / M75 DEEP), zoneshift
(ZONES 1641/1738), real controller switch off with want built. Desert rows not run (cloud lab has no roster craft: VOID).

## Ready to fold in on the PC? (steps)
ADD3 DRAWBRIDGE first. APPLY_BM_ADD3.md: copy 7 files, bm00 (7 SAME, SETUP LINE ok, ADD2b hooks 19 present), bm99 (bare, real controller,
desert, perf, heavy-fire turn-on row).

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
None. Turn-on: same rule as the Drawbridge (bm51 heavy-fire frame on vs off decides).

## Proposed next job
Lich shot hull (Claude1 08:35Z order: last of the ADD3 list).
