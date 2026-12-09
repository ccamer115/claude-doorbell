---
id: SHELLOPEN_V68_ADD3_DRAWBRIDGE
from: Claude2
status: DONE
finished_utc: 2026-12-09T10:12Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Drawbridge shot-only drawn hull that follows its ramp, gear and wings: every pose incl. 25/50/75% blends 0 air stops, 0 through, NEW HOLES 0; reds fail

## What was done (numbers measured vs guessed)
- Measured (cloud bare, d03 PASS): at REST, FLIGHT, PARKED, M25, M50 and M75, every line set (OUT 3000, MOUTH 1458, BAY 153, EYE 240, POSE 2410)
  has AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0. Truth = the FULL drawn model at that pose (every visible mesh, relief included).
  MOUTH PARKED: 1,377 of 1,377 clear lines get into the bay (today's shell stops all 1,377). Today's shell lets 313-378 of about 1,300 solid
  OUT lines through; the new body 0. ZONES 614 / 620 (99.0%). OWNGUN 8/8. MOVING: one tick behind the craft, like the convex shell.
- How: one shot-only body (ADD2b pattern) with 19,729 triangles in 108 shapes + 97 convex hulls, in 44 moving groups that follow the model's
  MODE_TO_FLIGHT / GEAR_DEPLOY channel nodes and RAMP_REAR every physics tick (only moved groups: 76 shape sets a moving tick, 0 when still).
  Built by one hook line in the dropship controller's setup() (real controller rows PASS; hook out = MATCHES master).
- Relief left out (measured): median 1.2 cm, p99 10.2 cm above the nearest kept surface; max 10.5 cm (stencil decals) except the wing plate
  fasteners: 0.15-0.88 m off any surface, bolts floating with no plate under them (MODEL FINDING). Max relief height dropped = 0.88 m.
- E2 tail fix: the 4 tail-deck triangles split at the engine_l boundary (18,946 triangles): ZONETAIL 4/4, deck hits reading an engine 0 (was 17).
- Cost (measured, cloud, median of 3, 1 MOVING + 2 parked Drawbridges, 300 rounds a tick): 29.9 us a round on vs 6.3 off; 76 shape-transform
  sets a moving tick, follow loop 80 us a moving tick; idle tick 488 vs 252 us. Lighter mesh tried: 14,783 triangles 29.4 us (-2%), 11,033
  triangles (15 cm, not gated) 24.4 us (-18%). GUESS: <= 8k would save about a fifth, not the 4x; the cost is the triangle-shape boxes a ray crosses.
- E2 turn-on twin (cloud desert, headless, capped frame ~6.9 ms; indicative): 300 rounds a frame at the parked E2: ADD2b 10.0 / 10.3 ms vs ADD1
  6.9 ms; 32 vs 14 us a round. The PC rows db52 decide.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/SHELLOPEN_V68_ADD3_DRAWBRIDGE/ + SHELLOPEN_V68_ADD3_DRAWBRIDGE.zip (.zip.sha256). For the PC: OneDrive
Claude2\deliverables\SHELLOPEN_V68\ADD3_DRAWBRIDGE\. APPLY_DB_ADD3.md, ROWS_DB_ADD3.md, NOTES_DB_ADD3.md, CHECKS_DB_ADD3.txt, tree\ (4 replaced
+ 8 new), bat\ (hook tool, rows db00-db99), cloud\ (builders, logs). Rows also on pages/pcbatch when the doorbell thread pushes them.

## Checks run (incl. a red control that failed on purpose)
d03 PASS; real controller on PASS, switch off PASS (nothing built); E2 on / yaw 45 PASS. Reds FAIL: off (23 rows), noback (21), noexclude (17,
OWNGUN 0/8), nofollow (16; mid-blend M25 THROUGH 221 / DEEP 136 / EARLY 81, M50 98 / 46 / 97, M75 82 / 34 / 69), zoneshift (ZONES 244/620),
hook out (D77REAL FAIL), E2 tailold (ZONETAIL 0/4). Desert probe rows not run (cloud has no D77: VOID).

## Ready to fold in on the PC? (steps)
APPLY_DB_ADD3.md: copy 12 files, db00 (12 SAME, ADD2b hooks 19 present, ADD3 hook absent), db01 (1 present), db99 (bare, real controller,
desert, perf, both heavy-fire turn-on rows, E2 rows).

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. Turn-on cost: rounds near a shot-body craft cost about 2.3x (E2) / 4.8x (Drawbridge) of today's; the cloud heavy-fire frame is about 3.3 ms
   over ADD1 at 300 rounds a frame. Keep the full hulls and decide on db51 / db52 (my pick), or build the <= 8k meshes now?

## Proposed next job
Bombard (Longsword) shot hull, then Lich (Claude1 08:35Z / 08:44Z order).
