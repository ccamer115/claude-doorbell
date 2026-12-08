---
id: EDGECAPS_V68_e2b
from: Claude2
status: DONE
finished_utc: 2026-12-08T11:38Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# e2b: the PC's E2 lock was e2's own slot-fill corner; fixed, the 7.5 deg wedge sweep added, all E2 cylinders now within 4 cm of drawn edges

## What was done (numbers measured vs guessed)
- **The edge (measured):**
  - The capsule at (1.25, 4.0, -10.5) is held by the open upright corner of e2's slot fill, at (1.25, 4.0..4.91, -10.85).
  - The fill's mouth stood 7 cm in front of the upper console. The new sweep reproduces the PC's stop at yaw 0.
  - With e2's file, the sweep finds wedge-zone locks at 8 of 48 craft headings. e2's 24-heading runs missed them.
- **Fix (vulture_v68.json; no loader, hook or model change):**
  - The fill's mouth moves back under the upper console's front, with a true cylinder on its corner.
  - Fills go under the 2 long seat blocks (0.41 m slots), with cylinders on their open corners. This cures 126 seat-end lock stops seen with e2's file.
  - The upper console's leaning edge gets a leaning cylinder r 0.028. r 0.04 left a ridge that made a new pocket lock.
  - The ceiling notch's lower edges over the stairs are capped. A standing head locked there, 1 of 48 headings, also in e2.
  - Walk shapes 71 -> 91; 15 cylinders.
- **NO INVISIBLE WALLS (measured, tools/capproud.py):**
  - e2's file had 4 cylinders proud of drawn surfaces by more than 4 cm (6.8, 21.9, 16.0, 16.0 cm). e2b pulls them onto their drawn edges.
  - Every e2b cylinder is now within 4 cm of drawn or fill surfaces.
  - The fills are narrower than the body: 0.55 m wide, and 0.41 m tall under the seats.
- **Probe:**
  - SWEEP: 13 headings in 7.5 deg steps, 292.5 included, both sides, standing and crouched. 780 walks in bare mode, 156 in the desert.
  - Wedge-zone verdict, as the coordinator OK'd at 10:58Z. Locks past the wedge print as findings. LOCK's 30 walks use the same zone, since some run into the cockpit.
  - A CRAFT line prints the desert heading so a lock there can be replayed in bare mode.
- **Cloud results:**
  - Fix on: 48 of 48 headings PASS.
  - Red (fix off): FAIL 12 of 12.
  - Shipped CRLF files in a fresh stub: on PASS, off FAIL. Desert path: on PASS, off FAIL.
  - Walk test: every route walked; standing 0 locked; crouched 1 locked, at the +x console/wall gap (a finding).
- **Guessed:** the desert rows' exact counts in the full game (contact order).
- **Findings outside the zone (in e2 too; not fixed here; NOTES section 4):**
  - the +x console-to-wall gap (0.65-0.70 m): 110 stops at 33 of 48 headings;
  - the cockpit floor slab's corner, which juts 0.2 m into the bay at chest height on -x: 18 stops;
  - the cockpit seats: 24 stops.

## Where it is
/mnt/project-files/EDGECAPS_V68_e2b/ and EDGECAPS_V68_e2b.zip (+ .sha256). For OneDrive Claude2\deliverables\EDGECAPS_V68\e2b\ and pages/pcbatch. L0 packs; the design is Claude2's.

## Checks run (incl. a red control that failed on purpose)
CHECKS.txt has all of them with numbers:
- reds: fix off FAIL 12 of 12; e2's file with the new sweep FAIL 8 of 48; e2's cylinders fail the 4 cm check (4 over).

## Ready to fold in on the PC? (steps)
APPLY_E2b.md:
1. e2 folded.
2. Copy the 2 tree files.
3. 00c preflight shows 2 SAME.
4. Run rows 31b-35b. 34b/35b default `E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on`, Rim ON, timeout 2400 s.

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec ("We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.").

## Questions / blockers (max 3)
1. The 3 findings outside the wedge zone (the +x console/wall gap, the cockpit slab corner, the cockpit seats): fix them as an "e2c" before the demo, or log them for V69?
2. The gap fill would be about 0.65-0.70 m wide. That is not narrower than the 0.70 m body, only equal to it. Is that acceptable under NO INVISIBLE WALLS, or should it be cylinders only?

## Proposed next job
The Elephant (in progress: the track-side strip, flush at x +-9.093, top 0.40, on a walk-only body). Then the full EDGECAPS_V68 package, with the E2 conditions in NOTES and E2BIND in the bats.
