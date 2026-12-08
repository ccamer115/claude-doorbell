---
id: EDGECAPS_V68_E2
from: Claude2
status: DONE
finished_utc: 2026-12-08T09:39Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# E2: a standing player now gets through the Trebuchet E2's cockpit door (routes 20 -> 23 of 23), and the dead locks beside the cockpit stairs are gone (0 at all 24 headings tested, was 3-9 of 29 walks at every heading). One data file and 2 hook lines in aboard.gd, behind the same switch edgecaps_v68. Models untouched.

## What was done (numbers measured vs guessed)
- **Found with caps off (the game today), measured:**
  - A standing player cannot pass the cockpit door. The door's two cap plates are each one convex wrap of a notched plate, so the wrap fills the notch's top corners. Routes standing 20 of 23 at every heading; crouched 23 of 23.
  - A player locks dead beside the stair wedge on +x at (1.05, 4.46, -10.67), between the wedge's sharp top side edge and the console. It locks at every heading.
  - A player sliding along the wedge's -x side stops dead at (-1.05, 4.0, -9.8). Seen at 1 of 24 headings.
- **The fix** (data/v68/edgecaps/vulture_v68.json, read through edgecaps.gd walk_fix() and walk_caps()). Everything sits on the walk-only layer 512, so shots and drawing are unchanged:
  - The door plates are split in their own plane, so the door is open to its drawn top (2.05 m).
  - The 0.55 m slot between the wedge and the console is filled up to the wedge's slope. The slot is narrower than the 0.70 m body, so no usable opening closes.
  - 9 true cylinders r 0.04 sit on the wedge's top side edges, the console's 2 corners and the door jamb's 4 inner edges. Each stands at most 4 cm proud of the drawn edge.
  - Walk shapes go from 71 to 83.
- **Measured with the fix:**
  - The probe passes at 24 of 24 headings: WALK 83/83, routes 23/23 standing and crouched, LOCK 0 of 30, REFUSE ok.
  - The walk test fan (about 8,000 walks) gives 0/0 LOCKED.
  - The shipped CRLF files PASS.
  - The probe's desert path PASSes in the stub.
- **Tried and dropped:** 12-sided convex posts on the jamb and console made new locks (5 of 24 headings). True cylinders made none. This is the same lesson as the Mammoth.
- **Logged, not fixed:** the real unstick sets bodies down 3-4 times per 8,000 walks. It happens at the ramp's side edges and on the ground beside the ramp, caps on or off alike. A lab arm showed the aboard collision exception is not the cause. The real cause was not found.
- **Guessed:**
  - the desert rows' LOCK count;
  - the frame cost (12 extra shapes on one static body; not timed).

## Where it is (exact paths; deliverables\<id>\)
- Cloud: /mnt/project-files/EDGECAPS_V68_E2/ and the flat zip /mnt/project-files/EDGECAPS_V68_E2.zip (+ .sha256).
- For the PC: PC_BATCH_2026-12-08\e2\ (unzip the flat zip there). OneDrive: Claude2\deliverables\EDGECAPS_V68\e2\.
- Read first: APPLY_EDGECAPS_E2.md, ROWS_E2.md, NOTES_EDGECAPS_E2.md, CHECKS.txt, FILES_E2.md.

## Checks run (incl. a red control that failed on purpose)
- **Reds that failed:**
  - Switch off: the probe FAILs at 24 of 24 headings (WALK 71/83, door standing 0 of 2, LOCK 3-9 of 29). The desert path FAILs (LOCK 7 of 29). The shipped files FAIL (LOCK 9 of 29).
  - A doctored collision file: exactly the entries that need the changed pieces are refused.
  - The patcher with a doubled anchor: rc 2, file unchanged.
- **Green:**
  - all of the above with the switch on;
  - the patcher on LF and CRLF (remove is byte-exact);
  - vulture_v68.json rebuilds byte for byte from the laptop's collision file.
- Full list: CHECKS.txt.

## Ready to fold in on the PC? (steps)
- Yes:
  1. Fold 95d and ANVIL_c first.
  2. Copy the 8 tree files. edgecaps.gd replaces ANVIL_c's; it is a superset.
  3. Run `python tools/patch_aboard_edgecaps68.py <tree> --check`, then `--apply`.
  4. Check that trebuchet_e2-collision.json is sha 69eb44ca....
- Rows 31-33 are headless and under a minute each. Switch ON when 31 and 33 PASS and 32 FAILs.
- Rows 34-35 (desert) are optional.

## Costa said (his words + time)
- 20:41Z 7 Dec (thread start): "We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good." Nothing new from Costa for this job.

## Questions / blockers (max 3)
1. What is the name of the V68 fold's Trebuchet E2 binding switch? Rows 34-35 need it (`set E2BIND=REACH_<switch>=on`); without it they print VOID.
2. The pre-existing unstick set-downs at the E2 ramp sides: put them on the V68 list for the E2 (my pick), given the 04:18Z rule that set-downs of standing players are not OK?
3. NO INVISIBLE WALLS: is it OK to fill a 0.55 m slot nobody can stand in, and to add cylinders that stand at most 4 cm proud of drawn edges? My pick is yes; these are the same post sizes as the Mammoth and the Anvil.

## Proposed next job
- The Elephant (EDGECAPS_DUMP_Elephant_model_only, Rim ground), then the full EDGECAPS_V68 package.
- For the E2 model thread (not done here):
  - split the door cap plates at the source;
  - draw or collide rounded edges on the wedge, the console and the jambs (then these loader fixes can go);
  - fix the dump's ramp hit piece, which is in the shut pose.
