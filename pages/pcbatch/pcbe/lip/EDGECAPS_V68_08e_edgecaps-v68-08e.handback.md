---
id: EDGECAPS_V68_08e
from: Claude2
status: DONE
finished_utc: 2026-12-08T11:38Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# 08e: Claude1's 01e questions answered from the PC logs; the 08d lip counter bug fixed (rows 01f/02f)

## What was done (numbers measured vs guessed)
- **5 of 23 not in (measured, PC 01e log):**
  - 3 lines (x -1.60, -0.60, -0.50) run into the drawn hull beside the opening and never reach the lip. Each side-steps 1.0-1.18 m.
  - 2 lines (x -0.75, -0.65) stopped **AT THE BAY LIP** at hull (-0.78, 1.77, -8.25).
- **The 08d probe had a bug:** it never counted lip stops. So 01e printed PASS with "0 stopped at the bay lip". By its own rule, 01e is **FAIL (2 lip stops)**. 02e had 8 lip stops, also uncounted. On the PC the caps cut lip stops from 8 to 2; in the cloud replay it was 10 to 0.
- **8 of 18 back out (measured):**
  - All 18 that got in left the bay.
  - 8 reached hull z -14 straight back.
  - 10 walked 7.5 m back and stopped on the sand at hull (-1.33, 0.90, -12.47), 3.9 m past the lip, under the hull's tail overhang (1.13 m of room for a 1.15 m crouched body). Each side-steps 1.04-1.13 m.
  - The walk-out did try, and this is not a trap. These 10 had been funnelled to x -1.29 on the way in, so they walk back under a lower part of the overhang. It is 01d's z -12.47 stop again.
- **08e fbwalk.gd (lip95 only):**
  - lip stops are counted and side-stepped (lock or not);
  - "left the bay" (past hull z -9.5) is reported apart from "out to z -14";
  - PASS needs 0 lip stops, 0 locks, 0 set-downs, 15+ in, and every walk that got in to leave the bay.
- **Guessed:** the 2 remaining lip stops sit at the +x end of the lip, by the opening's side jamb. If 01f shows they are locks, the fix is a true cylinder on that jamb (a 95e). I would ask first, since 95d is approved.

## Where it is
/mnt/project-files/EDGECAPS_V68_08e/ and EDGECAPS_V68_08e.zip (+ .sha256). For OneDrive Claude2\deliverables\EDGECAPS_V68\08e\ and pages/pcbatch. L0 packs; the design is Claude2's.

## Checks run (incl. a red control that failed on purpose)
CHECKS.txt:
- Answers are quoted from the PC's logs.
- fbwalk.gd 08e parses (Godot 4.7.2 --check-only). Its red, a broken copy, fails the parse.
- Not run in the cloud: it needs the real desert and the #95 site.

## Ready to fold in on the PC? (steps)
Test file only. Copy tree/tests/v68/unstick/fbwalk.gd over 08d's, then run 01f and 02f (ROWS_08e.md). 20e/21e need no rerun.

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec ("We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.").

## Questions / blockers (max 3)
1. If 01f's 2 lip stops are locks: may I cap the opening's +x jamb in a 95e (pelsite95.json), or does 95d stay frozen for the demo?

## Proposed next job
Run 01f/02f with the E2 e2b rows. Then the Elephant (in progress), then the full EDGECAPS_V68 package.
