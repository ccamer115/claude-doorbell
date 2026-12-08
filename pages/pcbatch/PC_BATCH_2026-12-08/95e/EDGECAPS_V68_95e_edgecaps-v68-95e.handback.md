---
id: EDGECAPS_V68_95e
from: Claude2
status: DONE
finished_utc: 2026-12-08T13:08Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# #95 lip stops: not the jamb but creases in the drawn bay floor; 95e rounds them with 9 walk-only cylinders (cloud: 0 lip stops in 1,112 lines, 95d 3)

## What was done (numbers measured vs guessed)
- Measured (cloud replays on the PC's own 01d/02d collider dumps, controller tick + the real unstick.gd): the PC's 2 lip stops (01e and 01f,
  hull (-0.78, 1.77, -8.25)) reproduce. A face of the drawn hull under the tail slides lines x -0.75..-0.50 to x -0.78. The drawn bay floor's
  crease at x -0.875 (a 0.25 m grid on a 22 deg cross slope, a saddle where the lip runs diagonally) then carries the crouched body's sphere,
  and the body stalls at its vertex (-0.875, 1.774, -8.30). A fresh body there walks free, so it is a stop, not a lock (as the PC's side steps said).
  Caps off: 6 of 51 lines stop there; 95d: 2 of 51. Nothing else is within 5 cm of the capsule; the jamb is not involved.
- 95e = 95d's cap file + 9 CylinderShape3D caps (r 0.06 m) on three crease lines (x -0.875 and -0.625 on the bay floor, x -0.89 on the ramp's
  ridge below the crest). Tops 6-13 mm over the walk surface; at most 3.8 cm over the drawn floor (one spot just past the crest). No code change.
- Measured: 95e 0 lip stops in 1,112 crouched lines (357 funnel lines from z -19 at headings 0, +-1, +-2, +-3; 755 direct lines up the ramp),
  0 stops in 46 lines crossing the cylinders, 0 set-downs. 95d on the same lines: 3 lip stops (the red).
- fbwalk.gd 08f: each lip95 stop says what it touched: "on the drawn hull (by design)" or "on the floor"; the verdict counts both. A lip stop
  is still a FAIL.
- Guessed: 01g PASS (0 lip stops); 02g FAIL about 8 lip stops (as 02f). The PC's own physics decides.

## Where it is (exact paths; deliverables\EDGECAPS_V68\95e\)
- /mnt/project-files/EDGECAPS_V68_95e/ and the flat zip /mnt/project-files/EDGECAPS_V68_95e.zip (+ .sha256). Unzip into PC_BATCH_2026-12-08\95e\.

## Checks run (incl. a red control that failed on purpose)
- CHECKS.txt items 1-8. Reds: 95d on the same lines (3 lip stops); caps off (6 of 51); loader with REACH_EDGECAPS_V68=off (0 caps);
  fbwalk parse with a broken line (parse error). PC red: row 02g (switch off).

## Ready to fold in on the PC? (steps)
- APPLY_95e.md: keep the 95d json, copy the 95e json + fbwalk 08f over, run 01g/02g. If 01g passes, the 95e json replaces 95d's in the V68 fold
  (no code change). If not, put 95d back and send the logs.

## Costa said (his words + time)
- Nothing new in this thread.

## Questions / blockers (max 3)
- None. If 01g shows a lip stop, its line now names what it touched.

## Proposed next job
- e2c (E2 cockpit: console/wall gap, slab corner, seats), then the Elephant, then the full EDGECAPS_V68 package (order: Claude1 12:29Z / 12:36Z).
