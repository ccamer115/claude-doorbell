---
id: EDGECAPS_V68_ELEPHANT
from: Claude2
status: DONE
finished_utc: 2026-12-08T15:12Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Elephant: 31 walk-only caps stop every lock found beside the tracks, at the 8 open track ends and on the ramp sides (3 ride heights); red off fails

## What was done (numbers measured vs guessed)
- **Where bodies lock today (measured, cloud, caps off):**
  - Beside each track unit's +z end (an upright ridge on the outer face).
  - At each of the 8 open track ends: the upper cover overhangs the end by 0.26-0.27 m under a standing head, and the body is pressed into the sand.
  - In the middle recess (head wedged under Col40 / Col38).
  - Crouched along the lowered ramp plate's convex side face.
  - Probe, caps off: WALKIN 77 / 95 / 85 locked at ride height 0 / -0.15 / +0.03; ENDS 12 / 1 / 10; a graze route LOCKED.
- **Fix:** data/v68/edgecaps/vehicles_v68.json (29 entries, 31 walk-only shapes, layer 512) through edgecaps.gd `vehicle_caps(v)`. One hook line goes in vehicle_v58.gd `_build_colliders`, after toewedge_v66's line. The parts:
  - track skirts and gap fills;
  - the strut foot and edge;
  - 3 sets of true cylinders (r 0.04 / 0.02);
  - a block at each open track end;
  - a head-height bridge in each middle recess;
  - a panel 2.5 cm proud of each ramp side.
  Every entry is box-matched to the collision model, so a rebuilt model refuses stale caps.
- **Probe (rows 36h / 37h):** HOOK, CAPS, REFUSE, WALKIN and ENDS at 3 ride heights, and 14 routes at both heights.
  - On: PASS, 0 locked everywhere.
  - Off: FAIL, as above.
  - The shipped CRLF files in a fresh stub give the same results. The E2 probe still passes with the new edgecaps.gd (lines added only).
- **Each v3 fix's own red:**
  - no end blocks: FAIL (ENDS 11 / 0 / 9).
  - no bridge: FAIL (1 at -0.15).
  - no ramp panels: FAIL (1 crouched lock at +0.03).
  - no side cylinders: FAIL (22 standing locks at +0.03).
- **NO INVISIBLE WALLS (measured):**
  - Fills only in gaps narrower than the body.
  - Cylinders at most 4.0 cm proud.
  - Biggest costs: crouched bodies stop 0.34-0.375 m sooner at the track ends (0.70 m on lines along the side), and the 0.72 m alcove behind each ramp side no longer takes a standing body.
- **Guessed:** the counts in the full game tree. The desert is not tested; the probe is bare, with 3 ride heights standing in for parked heights.

## Where it is
/mnt/project-files/EDGECAPS_V68_ELEPHANT/ and EDGECAPS_V68_ELEPHANT.zip (+ .sha256). For OneDrive Claude2\deliverables\EDGECAPS_V68\ELEPHANT\ and pages/pcbatch. L0 packs; the design is Claude2's.

## Checks run (incl. a red control that failed on purpose)
CHECKS.txt has the numbers.
- Switch off (row 37h): FAIL.
- Each v3 fix taken out: listed above.
- Refusal: Col21 moved 1 cm, and exactly its 3 entries are refused.
- Hook patcher: check / apply / apply again / check on a CRLF copy of the real vehicle_v58.gd. The result is byte-equal to the probed file.

## Ready to fold in on the PC? (steps)
APPLY_ELEPH.md:
1. #95 and E2 folded.
2. Copy the 7 tree files.
3. `python -I tools\hook_vehicle_v58.py <tree>\fps\v58\vehicle_v58.gd --apply`.
4. 00h preflight: 7 SAME and HOOK present.
5. Rows 36h (PASS) and 37h (FAIL), headless, timeout 1500 s each (cloud 4-8 min).

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec ("We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.").

## Questions / blockers (max 3)
1. NO INVISIBLE WALLS: the end blocks fill a 0.26-0.27 m recess (narrower than the body) under each track cover's overhang. This removes the lock, but crouched bodies lose 0.34-0.70 m of approach there, and the ramp-side panels close a 0.72 m dead-end alcove to standing bodies. OK as is?
2. A V68 item, like E2's ramp-side one: set-downs at the rear track ends. ENDS walk-ins give 2 with caps on and 4 with caps off. Standing bodies are pushed head-first under the hull side pieces' sloped undersides. No fill is proposed, because crouched bodies use that space.

## Proposed next job
The full EDGECAPS_V68 package (E2 conditions, E2BIND rows 34-35, walls v2b, ramp-side set-downs, e2b, 08e) in this thread.
