---
id: EDGECAPS_V68_FULL_ADD5
from: Claude2
status: DONE
finished_utc: 2026-12-08T23:16Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# FULL addendum 5: the 34c E2 cockpit lock corner (door jamb cap vs deck shelf edge) capped with true cylinders, JAMB34C probe + red; Elephant hook tool shipped
## What was done (numbers measured vs guessed)
- Measured: the PC's walk stops in the same spot in the cloud ((-0.368, 5.201, -11.945)). That spot is the corner of the -x cockpit-side jamb cap (r 0.04, e2b) and the deck shelf's 5 cm edge at 5.97-6.02 m, a crouched body's shoulder line. The jamb cap stands 4 cm past the shelf edge; with the switch off there is no corner.
- The cloud does not reproduce the PC's 8-of-8 hold: 0-3 of 8 dead over every variant tried (headings, tilts, crouch heights, far origin, bobbing, 676 poses). Cause of the hold in the real game: not identified (guess: contact order).
- Fix: e2_deck_shelf_edge, 2 true cylinders r 0.04 along the shelf edges, flush with the jamb caps (4.0 cm proud; 0 over 4 cm). Corner stops 215 -> 0 of 1,190 walks.
- Why the cloud missed it: not standing-only (the crouched 120 deg walk ran at 48 headings) and not flat ground (tilts change nothing). The cloud stopped there but stepped out, and its probe only flagged 6+ of 8 dead.
## Where it is
/mnt/project-files/EDGECAPS_V68_FULL_ADD5/ + EDGECAPS_V68_FULL_ADD5.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\FULL_ADD5\.
## Checks run (incl. a red control that failed on purpose)
CHECKS_ADD5.txt. Green: bare 48/48 PASS, desert path PASS. Reds: --redjamb FAIL (CORNER 25 bare, 6 desert path); FULL's json FAIL (CORNER 25); off FAIL.
## Ready to fold in on the PC? (steps)
APPLY_ADD5.md: 2 tree files; 01n adds the Elephant hook line (HOOK absent fix); 00n (2 SAME + HOOK present); 99n (31d-35d, 38r, 39r, 36i, 37i). 34d decides the E2 caps.
## Costa said
Nothing new in this thread.
## Questions / blockers (max 3)
1. The 34c log (CRAFT line) never reached the cloud; if 34d still locks, please send its log.
## Proposed next job
None from this addendum.
