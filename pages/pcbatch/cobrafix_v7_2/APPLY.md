# COBRAFIX v7.2: the RAIL target on sand the seat can see, plus a closed-loop aim (Claude1, 10 Dec 2026)

Fiction: a video game. Replaces v7.1 (same patch file name, a superset of it).

## Order on the PC
BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <src>`, then `python tools\patch_cobrafix_v7.py <src> --check` (want "check OK (board, aim, noback, railtarget)"), then the same without --check.
Rows run with **REACH_SURVIVAL_V67=off**.

## Why 800 m could never work
The Cobra parks at (6, 47, 150). From its seat camera (about 51 m up), a ridge about 145 m ahead of the nose (crest 45.6 m at z 290-300) hides everything along the nose past it. The ground past about 700 m has no collision, so camera rays find nothing there.
So the cross ray for an 800 m target ended in the air: the aim point was the end of the ray, which caused the 559-583 m give-ups on the PC and in the cloud.

## What v7.2 adds
- **RAIL target (railtarget).**
  - The probe searches headings, 15° steps either side of the nose, and distances from 0.9 x guns.range down to 420 m. It takes the first point where a ray from the seat camera hits the sand within 15 m of the point. `fwd` turns to that heading; the turret traverses all the way round.
  - **Cloud result: 440 m at +120° from the nose**, in all 3 runs. That is the farthest sand the seat sees above RAIL's 400 m landing rule. Nothing along the nose qualifies.
  - The search prints `COBRA rail target <d> m at <deg>`. If no heading shows sand, it says so and RAIL fails on its own reach rule.
- **AIM (aim).** `_aim_seat` is now a closed loop on where the cross actually lands. It fixes the bearing first, then the distance, waits 6 frames after each mouse move, and needs 2 good reads in a row.
  - Why: the old yaw loop left the cross 30-120° off the line (aim_point x from -375 to 713 for a target at x 6). So "distance within 15%" passed or failed by luck.
  - Cloud: 246 and 249 m for 220, 0.003-0.020 rad off the line; 439 and 458 m for 440, 0.008-0.028 rad off.
- **Board and NOBACK:** unchanged from v7.1.

## Cloud results (headless, fold2 + v6 + v7.2, survival off, cloud_results/)
- **Arm:** BOARD, PROMPT, LOCK, HOLD and UNLOCK all PASS. Both aims converge, and the rail target is 440 m at +120°.
- **red_unbind:** boards, then LOCK/HOLD FAIL (the red bites).
- **Survival-on fail-fast:** FAILs in 47 s.
- **Firing:** PAIR, RAIL and NOBACK can't be judged here, because one LMB click fires nothing headless. The PC judges them; PAIR passed on the PC in v6.
- **v5-shaped probe:** v7.2 applies to a v5-shaped probe (v4 board_anchor lines, a gate before `var UL`, CRLF). --check is OK, it applies once, and a second run prints "already applied".
