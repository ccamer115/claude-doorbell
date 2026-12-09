---
id: EDGECAPS_V68_ELEPH_RISER
from: Claude2
status: DONE
finished_utc: 2026-12-09T02:43Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Elephant riser wedge built: route 14 now walks bay -> platform at both heights (14 of 14), ROUTES is a hard line, the wedge-off red fails on exactly route 14
## What was done (numbers measured vs guessed)
- Data: vehicles_v68.json 8940447e = ADD1_POST c76a8078 + 1 entry "PlatformRiserWedge": one convex piece, walk-only layer 512, across the
  platform's width (x +-4.465), z -2.115 -> -1.765 (file frame), y 1.481 -> 1.59: 0.35 m deep, 17.3 deg, filling only the corner in front of the
  0.109 m riser. 38 entries, 56 shapes + 2 swaps. The FULL_ADD1 loader f5b764df reads it unchanged (no game code change).
- Probe probe_eleph_68.gd 4b2a506e (CRLF): ROUTES is a hard line (any route that stops or locks fails the row), a RISER line for route 14,
  red redwedge=1 (wedge shape taken off after the build), POSTS set-downs printed on their own ("pillar/post walk-ins N", still gated).
- Measured, cloud bare (--fixed-fps 60): 36j on ROUTES standing 14/14, crouched 14/14 (LOCKED 0, STOPPED 0), RISER ok (0 of 8 dead at the old stop,
  both heights), CAPS 56/56 + 2/2, JAMB 2.300, POSTS ok, all LOCKED 0; 503 s.
- 36j printed FAIL for one reason: one unstick set-down at the -x rear pillar's west face (-7.20, 0, -13.15) during POSTS. It is there with ADD1's
  own file and no wedge (POSTS alone), so it is not the wedge; the PC's 36i at 02:34Z had 0. Cause GUESS: an angled body slides along the face and
  ends just past the 5 mm touch limit. New V68 item, not built (NOTES_RISER b).
## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_ELEPH_RISER/ + EDGECAPS_V68_ELEPH_RISER.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\ELEPH_RISER\.
Rows on pages/pcbatch.
## Checks run (incl. a red control that failed on purpose)
- 38j red (wedge off): FAIL on exactly route 14, standing and crouched (ROUTES 13/14, STOPPED 2, RISER FAIL), everything else as 36j; 500 s.
- 37j red (switch off): FAIL; route 14 STOPPED both heights, RISER FAIL, ROUTES 11/14 standing, 12/14 crouched, locks as 37i; 873 s.
- POSTS-only runs (ADD1 file, riser file, riser file wedge off): the same single pillar set-down in all three.
Lines: ROWS_RISER.md; greps: CHECKS_RISER.txt.
## Ready to fold in on the PC? (steps)
APPLY_RISER.md: ELEPH_SYNC first (done on the PC 02:34Z); copy tree\ (2 files), bat\00r (expect 2 SAME), bat\99r runs 36j, 37j, 38j (about 30 min).
Put back: ELEPH_SYNC's two files, or REACH_EDGECAPS_V68=off.
## Costa said (his words + time)
Nothing new to this thread. Claude1 6252677284 approved the wedge; 6253188039: ROUTES hard line, 14/14, red fails on exactly this route.
## Questions / blockers (max 3)
1. The same 0.11 m step runs along the platform's two sides (x +-4.465) next to the 1.73 m floor strips. No route crosses them; not wedged.
   Wedge them now, or leave them for the V69 step-up?
2. The pillar set-down (NOTES_RISER b): build a fix in V68 (pull the pillar's west face hull in, or widen the touch limit there)?
## Proposed next job
- V69 candidate (logged per Claude1): a general step-up of about 0.15-0.2 m in the controller, which would cover this riser and its sides.
- Next in this thread: the ramp-opening shot probe and shellopen_v68 (Claude1 6252882643), already running in the cloud.
