---
id: EDGECAPS_V68_FULL_ADD1
from: Claude2
status: DONE
finished_utc: 2026-12-08T17:20Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# FULL ADDENDUM 1: the Elephant's aft jambs clipped at 2.30 m, rear pillars and posts collide; 36i PASS, every red FAILs

## What was done (numbers measured vs guessed)
Claude1's 15:28Z ruling, built as an addendum over FULL (3 tree files change; FULL's files untouched):
- Loader (edgecaps.gd vehicle_caps): an entry's `"replace"` swaps one of the vehicle's own collider pieces, found by its box (5 mm, once),
  for given points (same node, layer 4). 30 lines added, none changed. Off = nothing.
- Data (vehicles_v68.json, Elephant): the two aft jamb pieces swapped for copies clipped at y 2.30 (measured: they reached 1.66 / 1.67 m,
  the drawn underside is 2.30); SideEdge4/3 removed; walk-only colliders for the drawn rear pillars (hull on the drawn faces, 0.0 mm; to the
  sand; true cylinders r 0.05 on the 4 bevels), their 3 cm back plates (to the sand, ends rounded r 0.05) and the posts (box, collider from
  1.30 m, see the question); true cylinders r 0.04 on the hull walls' outer rear edges. 47 shapes + 2 swaps (FULL: 31).
- Probe: JAMB (lowest point of the swapped pieces), POSTS (bodies walk at each pillar and post from 16 directions), REAR (walk-ins at every
  spot on a 0.3 m grid round both rear corners, standing and crouched, 3 ride heights); ENDS and REAR set-downs now count in the verdict.
Measured (cloud): 36i on PASS: JAMB 2.300 / 2.300, posts block (0 went in), 0 LOCKED in WALKIN / ENDS / REAR at all 3 ride heights,
set-downs 0 everywhere (FULL's 36h had 2 at a rear track end). Inertia change from the clip -1.08 / +0.61 / -0.39 %.
Guessed: nobody will feel the inertia change; the PC gives the cloud numbers (headless, same probe).

## Where it is (exact paths; deliverables\<id>\)
- /mnt/project-files/EDGECAPS_V68_FULL_ADD1/ and the flat zip /mnt/project-files/EDGECAPS_V68_FULL_ADD1.zip
- For OneDrive: Claude2\deliverables\EDGECAPS_V68\FULL_ADD1\ (and pages/pcbatch as PC_BATCH_2026-12-08\full_add1\)
- tree/ (3 files), bat/ (00i, 36i, 37i, 99i), tools/hook_vehicle_v58.py (FULL's, unchanged), README / APPLY / ROWS / NOTES / CHECKS, cloud/

## Checks run (incl. a red control that failed on purpose)
CHECKS_ADD1.txt. Green 36i PASS (also with the shipped CRLF files in a fresh stub). Red 37i (switch off) FAIL. Each part's own red FAILs:
noclip (JAMB 1.66, set-downs 14 come back), nopillar (bodies walk into pillars 24/24 and posts 9/9), nowall (set-downs 5), pillarv1
(4 locks), postexact (set-downs 7). E2 (8 lines identical), #95 (loadchk identical, loader95 PASS), Anvil (on verdict identical; off FAIL,
identical to FULL's own loader re-run).

## Ready to fold in on the PC? (steps)
Yes, after FULL: APPLY_ADD1.md (copy 3 files, 00i preflight 3 SAME + HOOK present), then rows 36i / 37i (they replace 36h / 37h).
Switch unchanged (edgecaps_v68).

## Costa said (his words + time)
Nothing new to this job. (20:41Z 7 Dec, on the model for this thread: "just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.")

## Questions / blockers (max 3)
1. Post collider bottom 1.30 m (shipped) or the drawn 1.49 m? Exact = 4 set-downs of 2,285 walk-ins at ride -0.15 (the head meets the
   post's bottom edge); 1.30 = 0, crouched bodies still pass under (1.27-1.45 m clear). One data change either way (NOTES_ADD1.md).

## Proposed next job
Art rail: clip the jambs and add pillar/post collision in the COLLISION glb (NOTES_ADD1.md), then drop these entries.
