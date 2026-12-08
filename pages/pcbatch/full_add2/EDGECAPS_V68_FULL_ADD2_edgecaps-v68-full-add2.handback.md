---
id: EDGECAPS_V68_FULL_ADD2
from: Claude2
status: DONE
finished_utc: 2026-12-08T18:15Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# FULL addendum 2: rescue_r7 v3 back (rows 18e/19e), E2 bare stand-in gets in_space (0 errors, same verdicts)
## What was done (numbers measured vs guessed)
- Rows 18/19 VOID on tree 2: FULL shipped rescue_r7.gd a0acf574 (95d v1) and 95d's 18/19 bats (no Rim ON), so it undid L0's 08d item D
  (v3 8dd04f43 + 18e/19e). Measured by sha. ADD2 puts v3 back and ships 18e/19e byte for byte. Not run here (merge02_reach).
- E2 log spam: reproduced in the cloud with the real vulsettle.gd: 208,495 errors / 65 MB (on), 203,101 / 63 MB (off). With
  `var in_space := false` on the stand-in: 0 errors, 3.9-5.6 KB logs, verdict lines identical (on 8, off 48, yaw 45 = e2c's line).
- Real Vulture: has in_space (controller.gd line 44, the only attach() caller), read in the 28 Nov snapshot; the PC tree was not read (guess: same).
## Where it is
/mnt/project-files/EDGECAPS_V68_FULL_ADD2/ + EDGECAPS_V68_FULL_ADD2.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\FULL_ADD2\.
## Checks run (incl. a red control that failed on purpose)
CHECKS_ADD2.txt. Red: FULL's stand-in prints the 200k errors; ADD2's prints none. 19e stays the rescue red.
## Ready to fold in on the PC? (steps)
APPLY_ADD2.md: copy 2 test files, 00j (2 SAME), 99j (18e, 19e), then FULL's 31c/32c/33c.
## Costa said
Nothing new in this thread.
## Questions / blockers (max 3)
1. If 18e still pins 0 with v3 SAME, send the 18e place / by-frame lines (L0 can dig).
## Proposed next job
None from this addendum.
