---
id: EDGECAPS_V68_FULL_ADD3
from: Claude2
status: DONE
finished_utc: 2026-12-08T18:40Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# FULL addendum 3: rows 16k/17k, 190 bulkhead presses inside the #95 bay (cloud: on 0, off 38-40), Rim check line
## What was done (numbers measured vs guessed)
- Tree 2's 16/17: FULL's bats set Rim ON and the rear95 code is tree 1's, so no row-file revert on our side. Tree 2's result equals tree 1's
  Rim-OFF run (0/0, 10 of 10 in): the Rim was likely not in effect there (guess; the .env.txt and the new RIM line will tell).
- New route rear95k: the 10 lines + 190 standing presses into the bay's front bulkhead (hull frame, sand-independent). Shipped code run in a
  cloud harness on the PC's Rim-ON dump: on PASS 0 (touch_skips 583-589), off FAIL 38-40 set-downs; deeper-than-5 mm stalls 0.
## Where it is
/mnt/project-files/EDGECAPS_V68_FULL_ADD3/ + EDGECAPS_V68_FULL_ADD3.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\FULL_ADD3\.
## Checks run (incl. a red control that failed on purpose)
CHECKS_ADD3.txt. Red: 17k (off) FAIL; Rim env unset -> VOID.
## Ready to fold in on the PC? (steps)
APPLY_ADD3.md: copy fbwalk.gd, 00k (1 SAME), 99k (16k, 17k).
## Costa said
Nothing new in this thread.
## Questions / blockers (max 3)
1. Send tree 2's 16/17 .env.txt (or the 16k RIM line) if the Rim question needs settling.
2. Cloud only: one mouth-lintel press set a standing body down with the switch on (hull x -0.25 from z -11.8). Look at it separately?
## Proposed next job
None from this addendum.
