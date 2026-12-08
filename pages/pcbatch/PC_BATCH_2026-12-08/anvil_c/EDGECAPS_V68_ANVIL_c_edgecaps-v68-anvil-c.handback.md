---
id: EDGECAPS_V68_ANVIL_c
from: Claude2
status: DONE
finished_utc: 2026-12-08T07:59Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# ANVIL_c: the walkways can now be walked onto from the firing steps (up 94 of 94 at 47 corners, was 0), and 62 of the 66 walkway decks have a walking route. The new route passed a rail end that locks a body, so those rail ends got posts. 42 loader caps behind the same switch edgecaps_v68; REPLACES ANVIL_b's caps file, loader and probe.

## What was done (numbers measured vs guessed)
- **Corner walk-ups (Claude1 07:19Z: "build the walk-ups at the firing-step-to-walkway corners ... inside the drawn footprint"):**
  - Where a firing step (deck 0.38 m) meets a walkway (deck 0.76 m) at a ring corner, a walk-only walk-up (layer 512) rises 0.38 -> 0.76 m over 0.90 m (26 deg, the ANVIL_b pattern) and ends on the corner line, 2 cm into the walkway landing.
  - It lies inside the firing step's drawn footprint (between its open edge and the wall), on the step's own end landing, so it reads as the step offset.
  - Placed at **47 of 50** firing-step ends. The other 3 have no walkway landing at the corner (2 gates, 1 outward corner). The loader's new `"only"` list names the places.
  - Measured: up onto the walkway **0 -> 94 of 94**, back down 94 of 94, box and merged arms; the game's unstick set nobody down (0).
- **Outer rail end posts (found while checking):** the new route walks past the end of each walkway's outer rail panel (x +-5.62).
  - Measured: a body that grazes that end can lock dead. Straight walks from the walkway to the corner locked 1 of 94 with the walk-ups alone, 1 of 94 with caps off and 2 of 94 with ANVIL_b's caps. On the stub game, a walk into RAIL_0's outer end locks with caps off (7 of 8 directions dead). The lock is in the art collision. The walk-ups only make it a route.
  - Fix: ANVIL's own round post (r 0.0576 m), on those outer ends only. Graze locks 0 (box and merged). These ends face no other rail, so no gap narrows (gap check 0). The post stands 5.8 cm past the drawn rail end.
- **Walkway decks reached: 62 of 66.** Still jump-only: Command walkways 1, 2, 7 and 8, between a gate and an outward turret corner (no firing step meets them).
- **Crew treads:** logged for Astra/art (a visible rail or chain), not changed (Claude1 07:19Z).
- **Unchanged from ANVIL_b:** firing-step walk-ups up 250 of 250 and down 250 of 250; stairs up 14 of 16 and down 15 of 16 (the crew treads); walk-in locks 0 (59 box, 35 merged caps-off poses).
- **Caps-on sweep:** box 18 confirmed spots (ANVIL_b 33; walkway RAIL_3, whose outer end is posted now, went from 17 to 2), 0 reached by a walk-in. Merged: 232 marks, 0 confirmed.
- **Guessed:** whether the graze lock shows in the full game (the cloud saw it at 1-2 of 47 corners per run, order-dependent); that a 5.8 cm post past a rail end goes unnoticed (same size as ANVIL's and the Mammoth's posts).

## Where it is (exact paths; deliverables\<id>\)
- Cloud: /mnt/project-files/EDGECAPS_V68_ANVIL_c/ and the flat zip /mnt/project-files/EDGECAPS_V68_ANVIL_c.zip (+ .sha256).
- For the PC: PC_BATCH_2026-12-08\anvil_c\ (unzip the flat zip there). OneDrive: Claude2\deliverables\EDGECAPS_V68\anvil_c\.
- Read first: APPLY_EDGECAPS_ANVIL_c.md, ROWS_ANVIL_c.md, NOTES_EDGECAPS_ANVIL_c.md, CHECKS.txt, FILES_ANVIL_c.md. Picture: cloud/fs24_minusx_c.png.

## Checks run (incl. a red control that failed on purpose)
- Reds that failed:
  - caps off: corner up 0 of 94; stub probe FAIL (CAPS 0/532, CORNER up 0 of 10, LOCKS 3 of 31).
  - ANVIL_b's caps: corner up 0 of 94, graze LOCKED 2.
  - walk-ups without the outer posts: graze LOCKED 1 (box; 3 over every end).
  - a corner cap asking for a place that does not exist: warning, key refused, probe FAIL.
  - a changed anvil_layout.json (1 byte): no caps added, probe FAIL.
- Green: everything above; the PC probe on the stub game PASSes on the box arm and the merged arm. Full list in CHECKS.txt.

## Ready to fold in on the PC? (steps)
- Yes. If ANVIL or ANVIL_b is folded, copy 3 files: tree/data/v68/edgecaps/anvil_v68.json, tree/fps/v68/edgecaps/edgecaps.gd, tree/tests/v68/edgecaps/probe_anvil68.gd.
- If neither is folded: 4 tree files + `patch_anvil_edgecaps68.py --apply`, 95d first.
- Check data/v66/desert/anvil_layout.json is sha a4dabf79... (now in the stamp; a different file means no Anvil caps).
- Run rows 28-30 (replacing rows 25-27; timeout 1500 s). Switch ON when 28 and 30 PASS and 29 FAILs.

## Costa said (his words + time)
- 20:41Z 7 Dec (thread start): "We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good." Nothing new from Costa for this job.

## Questions / blockers (max 3)
1. Command walkways 1, 2, 7 and 8 stay jump-only. Keep that for the demo (my pick), or ask art for a drawn stair at that turret corner? A ground ramp there would sit outside the drawn footprint (1.56 m of run), the invisible-ramp case.

## Proposed next job
- Desert wall line (walline.gd: caps that ride the wall lift; 11 of 11 walk-ins lock at Vertex3's body, which stands on 2 concave plates with inverted faces), then Trebuchet E2 interior, Elephant, and the full EDGECAPS_V68 package.
- Logged V68 item, not built: a vehicle set down on top of a player pins the player. Fix = a spawn/set-down clearance check, not a stronger unstick.
