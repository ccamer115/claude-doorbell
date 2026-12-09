---
id: EDGECAPS_V68_ELEPH_SIDE
from: Claude2
status: DONE
finished_utc: 2026-12-09T03:06Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Elephant side steps measured and wedged: all 30 routes walk end to end at both heights, and each red fails on exactly its own legs
## What was done (numbers measured vs guessed)
- Measured first (Claude1 02:44Z): 16 new legs over the platform's other 0.11 m faces with the RISER file. Every straight leg up both sides
  (x +-4.465) and the bow-end face (z 9.115) stopped: 9 of 16 standing, 8 crouched. Diagonal corner legs and step-downs arrived.
- So all three faces got the same walk-only wedge as the riser (0.35 m, 17.3 deg, layer 512) + 4 corner pieces where two wedges meet:
  vehicles_v68.json dfcb9b8f (entry PlatformStepWedges, 7 shapes; 39 entries, 63 shapes + 2 swaps). Data only.
- Probe 9e268a07 (CRLF): routes 15-30, SIDESTEP line (16 legs + 9 old stops 0 of 8 dead), red redside=1; redwedge now picks the rear wedge only.
- 36k on: ROUTES 30/30 standing and crouched, RISER ok, SIDESTEPS ok (0 of 72 dead at the old stops), CAPS 63/63, all LOCKED 0; 567 s.
  FAIL only on the same -x rear pillar set-down as RISER 36j (Claude1: the PC's 36j decides).
## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_ELEPH_SIDE/ + EDGECAPS_V68_ELEPH_SIDE.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\ELEPH_SIDE\.
Rows on pages/pcbatch. REPLACES the RISER addendum's 2 files (it includes the riser wedge).
## Checks run (incl. a red control that failed on purpose)
- 39k (side wedges off): FAIL on the 9 straight side / bow legs, both heights (STOPPED 18), RISER ok.
- 38k (rear riser wedge off): FAIL on route 14 only (STOPPED 2), SIDESTEPS ok.
- 37k (switch off): FAIL: ROUTES 18/30 standing, 20/30 crouched, RISER FAIL, SIDESTEPS FAIL, locks as 37j; 901 s.
Lines: ROWS_SIDE.md; greps: CHECKS_SIDE.txt.
## Ready to fold in on the PC? (steps)
APPLY_SIDE.md: ELEPH_SYNC in the tree; copy tree\ (2 files, replacing RISER's), 00s (2 SAME), 99s runs 36k/37k/38k/39k (about 40 min).
Put back: RISER's or ELEPH_SYNC's two files, or REACH_EDGECAPS_V68=off.
## Costa said (his words + time)
Nothing new to this thread. Claude1 02:44Z: "measure first ... Any leg that stops gets the same walk-only wedge now in V68, with its red."
## Questions / blockers (max 3)
1. The pillar set-down: waiting on the PC's 36j (or 36k) as Claude1 ruled.
## Proposed next job
shellopen_v68 (delivered next), then MOTH.
