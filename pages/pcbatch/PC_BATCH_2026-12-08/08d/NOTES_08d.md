# EDGECAPS_V68 08d: answers to Claude1 review 6237926849 (items A, B, C)

Fiction: a video game. Claude2, 8 Dec 2026.

## How these were checked
- **The PC's own colliders:** the cloud rebuilt them from the json dumps that rows 01d and 02d wrote (`01d_rear95_on__edgecaps_95_on.json` and `02d_..._off.json` in PCLOGS_RIMON.zip, Rim ON). The dumps hold the hull, the boom, Rear95Ramp with its caps, Ramp95, WalkShell56 and the Rim height tile DesTile_57_56.
- **The test bodies:** the bodies walked with the controller's tick twin (ptick.gd), which runs the real `unstick.gd` with unstickdepth_v68 on (scripts in `cloud/cloud_tests/`).
- **Exact match:** the replay of the 01d/02d lines gives the PC's numbers exactly: caps on 5 of 5 in, caps off 3 of 5 in, with the same lines (`cloud/logs/crouch_on.log`, `crouch_off.log`).
- **Coordinates:** all are in the hull frame (x across the bay, +z into the bay, y up). The bay floor begins at hull z of about -8.6.

## A. Why the 02d red gave 3 of 5, and the decisive red
- **Why 3 of 5:** the caps change one thing only, the crossing of the drawn bay lip at hull z -8.6. The five 01d/02d lines were picked to span the bay's width, not the lip. Only two of them (x -1.50 and -1.25) cross where the bare lip stops a crouched body. The other three (x -2.25, -1.75, -1.00) get in with the caps on or off. So the red was right about the caps, but 3 of its 5 lines could never fail.
- **The lip, mapped:** 45 crouched lines, 5 cm apart, x -2.60..-0.40, on both of the PC's collider sets (`cloud/logs/lipsweep_on.log`, `lipsweep_off.log`):
  - caps on: 0 of 45 stop at the lip;
  - caps off: 10 of 45 stop at the lip. They lie in two bands, x -1.55..-1.20 and -0.80..-0.55. The body rests on Rear95Ramp / WalkShell56 at hull y 1.67-1.76.
  - Every other stop is the same in both arms (the drawn hull; see B).
- **Not locks:** none of the lip stops is a lock. Each one, probed in 8 level directions, is dead only straight ahead and walks away the other 7 ways. The bare lip is a step a crouched player can't walk over; it doesn't trap anyone.
- **The decisive red (rows 01e/02e):** `fbwalk.gd --route=lip95` runs 23 crouched lines over the two bands (x -1.60..-0.50).
  - Cloud expectation: caps on 0 at the lip, 20 of 23 in → `LIP95: PASS`.
  - Caps off: 10 at the lip, 10 in → `LIP95: FAIL`.
  - The other 3 lines stop on the drawn hull in both arms (x -1.60 and -1.30 under the hull's underside at hull z -13.4..-13.9; x -0.50 on the tail end face).
- **Also in 01d, and missed in the review:** `REAR95-OUT x -1.50 crouched/jumping: TRAPPED` at hull z -12.47. That failed 01d's own expected line ("no REAR95-OUT TRAPPED"). It is not a lock:
  - The walk back out drifted to x -1.33 and ran under the hull's underside. There the underside is at hull y 2.03 over sand at 0.90, which leaves 1.13 m of room for a 1.15 m crouched capsule. So it is blocked straight back only.
  - Probed at the PC's stop, the body walks away in 6 of 8 directions (`cloud/logs/exit_on.log`; moves of 0.98-1.14 m in 0.5 s).
  - 8 of 10 walk-outs from the bay get out in the replay.
  - `--route=lip95` now side-steps every walk-out that stops short, so a stop like this reads "not a lock (blocked straight back only)", and only a stop that can't side-step counts as LOCKED.
  - 02d's `x -2.25 crouched TRAPPED` at hull z 0.09 (caps off, inside the bay) got out jumping.
- **Seen, not asked, no change proposed:** some crouched walk-outs drift to the bay's -x side (hull x -1.8..-2.3). There, in the 45-line map:
  - caps on, 6 stop at the lip going out (hull z -8.63);
  - caps off, 8 stop further in (hull z 0 to -9.3).
  Every probed stop of this kind is blocked straight back only. One example, probed: dead 1 of 8 ways, it walks off sideways. None is a lock, and none lies on the 01e/02e lines.

## B. Row 16: standing lines blocked at hull z -15.63 and -10.84
This is not a bay-floor edge the caps miss. All 9 blocked standing lines stop against the drawn hull (`hull/Body`), as designed. Claude1's 04:18Z ruling applies: blocked standing, crouch to pass.
- **Hull end face (x -0.50, -0.25, 0, +0.25, +0.50):** these lines aim at the hull's tail end. They stop at hull z -15.62/-15.63 on its upright end face (z -15.27, normal (0,0,-1)). They are probe lines that hit real geometry. Crouched lines there stop at the same face.
- **Bay mouth (x -0.75 and -1.00):** these stop at hull z -10.84 under the bay mouth's hull edge. The underside is at hull y 2.93-3.0 over the ramp at about 1.1, about 1.83-1.9 m of room for a 1.9 m standing capsule.
  - The replay gives the PC's -10.84 for x -0.75 exactly.
  - In the replay, x -1.00 and -1.25 stop against the ramp with the hull overhead at -9.19; on the PC, at -10.84 and -11.26.
  - Same cause: the hull overhead.
- **Overhang (x -1.75):** this stops at hull z -14.75/-14.76 (PC and replay agree) under the hull's overhang, with the underside at y 2.71 over sand at 0.90 (1.81 m of room).
- **Crouched:** crouched (1.15 m), every one of these lines except the tail-face lines gets in.
- **Row 17 (red):** there, V61's set-downs carried standing bodies past the mouth in 5 cm hops. That is the bug unstickdepth_v68 fixed, not a way in.
- **Playtest bug?** No. The player is stopped by the hull they can see. NO INVISIBLE WALLS holds: no cap is near any of these stops.

## C. Rows 20/21: identical in both arms, leg 15 "timeout"
- **Leg 15 "timeout":** this is the 120 s walk running out in the middle of leg 15. The old default route had no "reached" state. A leg ended "pushed" (2 s after a 1 s stall) or "timeout" (12 s), and the last leg of every run reads timeout. It says nothing about the command post. The command post is neither moved nor blocked under the Rim; the walk never got there. 08d's fbwalk.gd now prints "walk time up (the 120 s walk ended mid-leg)" for that case.
- **Why both arms read the same (set-downs 0, touch_skips 0, 16 legs, 271 m):**
  - The legs are at most 12 s (about 54 m), while the buildings are 48-205 m from the player start. On the PC (row 20), 9 of 16 legs stalled 47.6-207.9 m short of their building and pushed 2 s, and 7 ran out of time. The player covered 271 m in 120 s.
  - touch_skips 0 with the switch ON shows that none of those stops was a head-on touch on a wall, so V61's test had nothing to set down either. The log doesn't say where the legs stalled; terrain slopes or low props is a guess.
  - The rows also lacked `REACH_EDGECAPS_V68`.
- **The decisive red (rows 20e/21e):** `fbwalk.gd --route=lean` makes the case the switch is about. The player stands 0.9 m from a wall, faces it and holds W for 2 s, at 90 wall spots found by rays round the Anvil, every 3rd crouched, with ANVIL_c caps on. Cloud, same protocol (`cloud/logs/p08d_*.log`, Anvil merged and ANVIL_c dumps):

| collision | unstickdepth_v68 on | off (red) |
|---|---|---|
| merged | 0 set-downs, touch_skips 109 | 13 set-downs on 11 of 90 leans |
| ANVIL_c caps | 0 set-downs, touch_skips 133 | 11 set-downs on 11 of 90 leans |

- **All wall spots:** with all of them (466-467 spots, all at once), standing: on 0 (touch_skips 791-814), off 57-69. Crouched: on 0 (630), off 40.
- **Not tried:** a route that steers the real player to each building over 2 minutes. Getting there depends on pathing the walk doesn't have, and a lean only counts if the player meets the wall head-on, which the old route rarely did.

## Owner of each item
All three are Claude2's (test design and test file). L0 only packs and ships, and the PC runner already sets Rim ON. Nothing here is L0's to fix.
