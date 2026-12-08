---
id: CS1_CORNERSOCKET (cornersocket_v68, game side of CS-1)
from: Claude2
status: DONE
finished_utc: 2026-12-08T18:54Z
machine: cloud
weekly_usage: not readable from a cloud thread
laptop_health: na (cloud only)
---
# Corner sockets in the game behind cornersocket_v68 (OFF)

What is built:
- the socket table
- corner-set hide
- Q3-A collar and Q1-B gate-column stand-ins
- build-any-time placement with a ghost and a firing-arc fan

The two fortress CTR-01s stand ON their v0/v16 sockets at offset 0. Every cloud gate passes, and every red fails.

## What was done (numbers measured vs guessed)
- **Socket table at load** (fps/v68/cornersocket/cornersocket.gd, attached by ONE marked line at the end of anvil_layout.gd setup).
  - One socket per hex corner, merged by x/z (merge_m 0.05), so rings that touch share a corner (Q2-A).
  - MEASURED in the stand-in:
    - 102 sockets from 102 ring corners. 0 are shared: no two rings touch in today's layout, so the sharing path is written but not exercised.
    - 22 gate corners.
    - Table built in 42-45 ms.
  - Corner sets match the CS-1 audit 102/102, gate pieces excluded (CS-1 section 4: the gate stays).
  - Rest yaw matches the audit at all 102. It is computed the audit's way: away from the inside hex centres, which also handles reflex corners.
- **Corner-set hide** (only where a turret stands).
  - Whole pieces on the corner (turret, socket, landings, nest...) leave their MultiMesh: the instance is scaled to 0.
  - Wall, walkway and firing-step pieces lose their last 2.75 m.
    - The R4 art already has those ends as separate meshes and boxes (RETURN_E/W + TIP_E/W, BOX_RETURN_* / BOX_TIP_*). The piece is redrawn from its own scene without them, using the layout's own _tips and _bake.
    - NO new art and NO art edits.
  - Collision is cut out of the merged wall chunks: each box is its 36-vertex run, found exactly. Without merging, it is cut from the ring bodies' shape owners.
  - Edge caps of hidden kit are disabled. They are found by name (cap index + place index, including ANVIL_c "only" lists).
  - Fortress v0 + v16 (MEASURED):
    - 18 pieces hidden, 8 ends cut
    - 110 boxes removed, 0 missing
    - wall-chunk triangles 82,236 -> 80,916
    - 6 caps off
- **Fortress turrets:** v0 and v16 are 0.000 m from their corners, yaw 90.0 (audit 90.0).
  - 0 overlaps with the kit, caps or collar for the pedestal AND for the head through a full turn (36 yaws).
- **Q3-A collar STAND-IN:**
  - One smooth ramp, r 2.75-3.6, height straight from one deck to the other (0.385 -> 0.755).
  - An inner shroud from the ground to 2.45 m.
  - A rail just outside r 3.6 on round posts. The rail stops where the decks come in.
  - Two lessons from the gate (MEASURED):
    - Stepped plinth boxes locked the capsule against the turret base (3/64 walks), so they became one smooth ramp.
    - A 1.9 m body on the 0.40-0.76 m decks hits the CTR-01 head ring, which starts 2.30 m up at r 2.71, and locked there (6/64). The shroud keeps heads out from under the ring: 0/64 locks.

    Astra's collar must keep both: no risers next to the turret, and nothing under the head ring.
- **Q1-B gate column STAND-IN:** cylinder r 0.9 (CS-1), the CTR-01 on top. Height 7.0 m is a GUESS, to be measured against the tallest gate vehicle.
- **Build any time:**
  - Key B (GUESS: check it is free in the V68 key table) opens the ghost. It snaps to the nearest free socket within 10 m (GUESS) and draws the firing-arc fan: 180 rays every 2 deg at muzzle height to 150 m, green clear / red stopped. The same key places.
  - Refused only when the corner is taken by a live turret, or a building is inside the keep-out (r 3.85 m, h 6 m).
  - A wreck is rebuilt in place, at the same index, so its AI target id and kill records stay.
  - cost_credits is 0 (GUESS) until Claude1 sets a price.
- fortturret.gd builds on add2 (the _node_for / cur_ref fix is included).
  - With sockets on, the fortress ids go to add_at_socket (offset 0).
  - With sockets off it is byte-for-byte add2 behaviour: all 7 turret gates rerun PASS.

## Where it is
/mnt/project-files/CS1_CORNERSOCKET/ and CS1_CORNERSOCKET.zip (flat). Files with sha16:

| sha16 | File | Note |
|---|---|---|
| 1bd6034a | game/fps/v68/cornersocket/cornersocket.gd | NEW |
| 9b235d3e | game/fps/v68/cornersocket/loader.gd | NEW (flag, controls, force_v66/reset) |
| 28dd43ce | game/data/v68/cornersocket.json | NEW; flags cornersocket_v68 **false** |
| 901b99c2 | game/fps/v68/fortturret/fortturret.gd | replaces add2's 82f2ab5b |
| 172e37fd | game/tests/v68/fortturret/probe_fort.gd | add2's + FORT-PLACE expects offset 0 when sockets are on |
| d96d8363 | game/tests/v68/cornersocket/probe_cs.gd | NEW PC probe |
| 33fc8ba5 | patched/fps/v66/desert/anvil_layout.gd | one marked line after `print("ANVIL layout ", stats)`; base 4f210753 = laptop fold copy |
| 2ee4fcf0 | patched/tests/operational/test_old_model.gd | PUTBACK rows fortturret_v68 + cornersocket_v68 after the survcicada row; base f5f7d916 |

- cloud_tests/: cs_stand.gd (the gates), still.gd (still + draw count), fort_stand.gd, cs.sh (how they were run)
- logs/: 22 gate logs
- media/CS1_before_after_v0.png: today vs sockets on, inside view + top view, for Costa's review page

## Checks run (cloud stand-in)
The stand-in is the REAL anvil_layout.gd and edgecaps.gd with the R4 kit models: kit only (no building models in the cloud), flat ground, merged collision, 505 caps.

| Gate | Green | Reds (each FAILS) |
|---|---|---|
| CS-OFF | PASS: no node, 82,236 triangles, 0 shrunk, key unbound, fortress turrets on their FORT_b 2.75 m spots | switch on |
| CS-TABLE | PASS: 102/22, sets 102/102, yaw 102/102 | nocut (sets 0/102) |
| CS-FORT | PASS | offset (2.75 m), wrongsocket (18 m, yaw 150), nocut (4 clips per turret) |
| CS-WALK | PASS: both turrets, both directions, reach <= 0.15 m, deck heights right; 64-walk lock sweep, 0 locks | nocollar (falls to the ground) |
| CS-BUILD | PASS: snap 0.000 m, fan stops 30 deg behind a 10 m box at 20 m (want 24-32), place, taken refused, keep-out refused then clear, gate turret 7.00 m up on r 0.90 column, it fires, wreck rebuilt at the same index | nosnap, nocolumn |

Turret gates with sockets off: place, fire, damage, los, ai, ai_othergame, credit, walk all PASS.

Draw calls (Mesa llvmpipe, still.gd camera, shadows on): 127 -> 171 with the 2 fortress sockets on, about +22 per occupied socket (4 cut-end meshes, ramp, rail). MEASURED here, not the PC perf walk. Merging a socket's cut ends into one mesh is the obvious trim if needed.

NOT run: the real game, AIBUDGET (rule 11: the AI hooks are unchanged since add2), nav bake around the collars, the test_old_model run.

## Ready to fold in on the PC? (steps)
1. Apply CTR01_FORT_b + add1 + add2 first. Then copy game/ over the tree, and apply the two patched files. Each is one marked line / two rows; the bases are the laptop fold copies listed above.
2. The switch stays OFF in data.
3. Run probe_cs.gd (Rim ON):
   - green: REACH_CORNERSOCKET_V68=on REACH_FORTTURRET_V68=on
   - off: no env, `-- --want=off`
   - reds: REACH_CORNERSOCKET_V68=on with --want=off; CONTROL=nocut / offset / wrongsocket / nocollar / nosnap / nocolumn
4. Also run probe_fort.gd with sockets on: FORT-PLACE now expects offset 0. CS-GROUND checks the collar foot on the Rim ground.
5. Run test_old_model (2 new rows).

## Costa said
CS-1 APPROVED 17:40Z 8 Dec: Q1-B slim gate column, Q2-A no wall between side-by-side buildings, Q3-A walk-round collar deck.

## Questions / blockers
1. The collar needs an inner shroud (or a raised head) because the CTR-01 head ring is 2.30 m up. Should Astra's collar art include it, as the stand-in does?
2. Build key B and cost 0 are guesses. Claude1 to confirm.

## Proposed next job
PC rows (probe_cs + AIBUDGET + nav bake round the collars); then swap the stand-ins for Astra's collar and column when they land.
