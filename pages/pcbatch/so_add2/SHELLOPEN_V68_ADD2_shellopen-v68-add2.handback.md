---
id: SHELLOPEN_V68_ADD2
from: Claude2
status: DONE
finished_utc: 2026-12-09T07:31Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# E2 shell: pods cut in both ramp states, no rounds stopped under the shut ramp or at the hinge, fewer air stops in every pod/gear/cabin region; a red per region fails

## What was done (numbers measured vs guessed)
- Measured (cloud bare, region lines from the drawn model, TODAY measured in the same run): UP 139 -> 0 of 153 and UPPLATE 144 -> 0 (part 8's
  1.87 m stop gone); HINGEPLATE 20 -> 0 (part 7's 1.13 m stop gone); HINGE 100 -> 4; CABIN 189 -> 118; CABING 130 -> 40; pods/gear wells
  fewer in all 16 rows (e.g. GEAR22G 182 -> 109, GEAR23 193 -> 150). PODS 8/8 now in both ramp states. MOUTH 874/874, PLATE through 0, NEW HOLES 0.
- How: pods 22/23 = 64/69 pieces built at set-up (new hook line), part 7 = 190 pieces ramp down, parts 7/8 notched (4+4) ramp up.
- Cost (measured): ray cost 5.6 -> 13.0 us (ramp down) / 13.4 us (up); enabled shapes 31 -> 401 down / 168 up. E2 walk A/B: PASS off/shut/open.
- Still air (report): pods/gear 109-179 of 200 lines; stair 95/100 (part 9); rounds fired inside the cabin leave through the hull (63-81 of 300).

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/SHELLOPEN_V68_ADD2/ + SHELLOPEN_V68_ADD2.zip (.zip.sha256). For the PC: OneDrive Claude2\deliverables\SHELLOPEN_V68\ADD2\
(inside SHELLOPEN_V68\: the hook tool reads ..\..\bat\'s put-back). APPLY_SO_ADD2.md, ROWS_SO_ADD2.md, NOTES_SO_ADD2.md, CHECKS_SO_ADD2.txt,
tree\ (3 replaced + 1 new), bat\, cloud\ (builders, logs). Rows also on pages/pcbatch when the doorbell thread pushes them.

## Checks run (incl. a red control that failed on purpose)
so71 on PASS, so73 yaw 45 PASS. Reds FAIL on their own regions: so72 off (22), so74 nopods (16, PODS 0/8), so75 add1pods (14, up 0/8),
so76 noup (UP, UPPLATE), so77 oldhinge (HINGE, HINGEPLATE), so78 oldp7 (+ CABIN, CABING), so79 nosetup, so65b noplate, so80 hooks out (put-back
sha MATCHES). Hook tool v2 tested in the PC folder layout (v1 then v2: same aboard.gd sha as the lab; BAD control changes nothing).

## Ready to fold in on the PC? (steps)
APPLY_SO_ADD2.md: copy 4 files, so00b (4 SAME, hook partial), so01b (hook present), so99b (so71-so82, 34v).

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. None blocking. Next per Claude1 07:17Z: ADD2b (shot-only trimesh per walk-in craft, back faces on), which also covers the stair (part 9), the
   pod/gear air convex pieces can't reach, and rounds fired inside the cabin.

## Proposed next job
SHELLOPEN ADD2b (E2 first), then ADD3 (Drawbridge first).
