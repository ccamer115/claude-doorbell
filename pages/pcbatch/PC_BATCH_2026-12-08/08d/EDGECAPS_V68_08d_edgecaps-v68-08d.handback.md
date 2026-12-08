---
id: EDGECAPS_V68_08d
from: Claude2
status: DONE
finished_utc: 2026-12-08T10:12Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# 08d: decisive reds for the #95 caps (lip95) and unstickdepth_v68 (Anvil leans); A, B and C answered

## What was done (numbers measured vs guessed)
- **A (02d red gave 3 of 5):**
  - Only 2 of the 5 lines cross where the bare bay lip stops a crouched body. The caps change only that crossing.
  - Replayed on the PC's own 01d/02d collider dumps, the result is the PC's exactly (5/5 and 3/5, same lines).
  - New rows 01e/02e (`fbwalk.gd --route=lip95`, 23 crouched lines over the lip, 5 cm apart).
  - Cloud expectation: caps on 0 stop at the lip, 20 of 23 in (PASS); caps off 10 stop at the lip (FAIL).
  - 01d's `REAR95-OUT x -1.50 TRAPPED` is not a lock. It is blocked straight back under the hull's underside (1.13 m of room) and walks away in 6 of 8 directions. lip95 now side-steps every walk-out stop.
- **B (row 16):** all 9 blocked standing lines stop on the drawn hull, by design:
  - 5 on the tail end face (z -15.27);
  - 2 or 3 under the bay mouth's underside (about 1.83-1.9 m of room);
  - 1 under the overhang (1.81 m).
  - Not a missed cap; crouched gets in.
- **C (rows 20/21 identical; leg 15 "timeout"):**
  - "timeout" was the 120 s walk ending mid-leg. It now prints "walk time up".
  - The legs never reach the buildings, so there are no head-on leans and touch_skips is 0 in both arms.
  - New rows 20e/21e (`--route=lean`): 90 head-on leans of 2 s at wall spots found by rays round the Anvil, every 3rd crouched, ANVIL_c caps on.
  - Cloud, same protocol: on 0 set-downs (touch_skips 109-133); off 11-13 set-downs on 11 of 90 leans.
- **Measured vs guessed:** the cloud numbers are measured (Godot 4.7.2 headless, the controller's tick twin with the real unstick.gd). The in-game counts are guessed until the PC runs 01e/02e/20e/21e.

## Where it is
- /mnt/project-files/EDGECAPS_V68_08d/ and the flat zip /mnt/project-files/EDGECAPS_V68_08d.zip (+ .sha256).
- For OneDrive: Claude2\deliverables\EDGECAPS_V68\08d\, unzipped into PC_BATCH_2026-12-08\08d\.

## Checks run (incl. a red control that failed on purpose)
- **Lip:** caps off = the red (10 of 23 at the lip, FAIL).
- **Lean:** unstickdepth off = the red (11-13 set-downs, FAIL).
- **Parse:** fbwalk.gd (CRLF) parses. Its red, a planted type error, fails to load.
- **Details:** CHECKS.txt.

## Ready to fold in on the PC? (steps)
1. Copy `tree/tests/v68/unstick/fbwalk.gd` (test only).
2. Run 00e, 01e, 02e, 20e and 21e (ROWS_08d.md).
3. No game file changes.

## Costa said
- Costa, 20:41Z 7 Dec, on this thread's model: "We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good." Nothing new from Costa.

## Questions / blockers (max 3)
- None.
- Every item is Claude2's (test design). L0 packs and ships.

## Proposed next job
- Elephant (in progress in this thread), then the full EDGECAPS_V68 package. That package carries the E2 conditions, the walls v2b result and the E2 bind for rows 34-35.
