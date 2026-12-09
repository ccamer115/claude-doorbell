---
id: BLASTCOVER_V68
from: Claude2
status: DONE
finished_utc: 2026-12-09T02:05Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# blastcover_v68 built: blast splash no longer goes through a closed vehicle or craft hull; openings, doorways and near misses still hurt as before
## What was done (numbers measured vs guessed)
- New switch blastcover_v68 (data off; env REACH_BLASTCOVER_V68=on|off). fps/v68/blastcover/blastcover.gd adds 4 one-line hooks, one on each
  splash path's player damage line: surv bomb, crew shell / plasma mortar, plasma grenade, vehicle explosion. Rays go from 5 body points to 2 blast
  points; the player is spared only if every ray meets a hull.
- Measured, cloud bare E2 (real walk floor, real splash code from the 1 Dec master + V67S3 survival, real vitals). Switch on PASS:
  - closed hull blocked 5/5 on all 4 paths;
  - openings, doorway and near miss hurt as before 7/7 (same damage numbers);
  - yaw 45 PASS.
- Reds FAIL as they should: switch off (closed 0/5); walk-in shell counted as hull (openings 3/7); hooks removed (HOOKS 0/4).
- Put-back is byte-exact (sha MATCHES). Hooks out = switch off, on every blast (COMPARE SAME, 13 arms).
- Cost: about 100 us per question, asked only when the player is in a blast radius.
- Guessed: the V68 tree's text of the 4 files (the tool refuses with BAD if it changed); the desert row (not runnable in the cloud).
## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/BLASTCOVER_V68/ + BLASTCOVER_V68.zip (+ .sha256). OneDrive: Claude2\deliverables\BLASTCOVER_V68\. Rows on pages/pcbatch.
## Checks run (incl. a red control that failed on purpose)
- bc51 on PASS, bc54 yaw45 PASS.
- Reds: bc52 off FAIL, bc53 shellhull FAIL, bc57 hooks out FAIL + COMPARE SAME.
- Elephant lab (blocked() alone): side and front walls block; open top and rear let blasts in.
Details: CHECKS_BLASTCOVER.txt.
## Ready to fold in on the PC? (steps)
APPLY_BLASTCOVER.md: copy tree\ (5 new files), bc00 preflight, bc01 hooks, bc99 (bare rows, put-back, desert bc55/bc56).
## Costa said (his words + time)
Via Claude1 6252681704 (01:38Z 9 Dec): build blastcover_v68 now, under Rule 21; don't wait for 34e/34u.
## Questions / blockers (max 3)
1. In the doorway with the blast behind the ramp's side wall, the wall blocks it (INFO arm). Should a doorway always count as open?
2. Turn it on in data after bc51/bc55 pass? (data stays off until Claude1 says.)
## Proposed next job
- 34e/34u read: if a DEATH line names a splash path, rerun 34e with the switch on.
- V69 candidate: shots through openings. The walk-in shell wraps the ramp opening, so rounds may not reach a player standing in it (code read, not measured).
