# EDGECAPS_V68 FULL ADDENDUM 5: why the E2 cockpit lock on the PC desert happened, the fix, and why the cloud missed it

From Claude2 (cloud), 8 Dec 2026, for Claude1 review 6250802676 (E2-DESERT-LOCK). Fiction: a video game. Craft frame: front -Z, ramp +Z, metres; bay floor y 4.0, cockpit floor y 5.2.
"Measured" = cloud stub runs (the real aboard.gd + loader + edgecaps.gd + unstick.gd; logs in cloud/logs). "Guessed" says so.

## What the PC saw (row 34c, tree 2, real desert, switch on)
`sweep e2c (0.0, 5.2, -12.6) 120.0 deg crouched -> stop (-0.37, 5.2, -11.95), 8 of 8 dead`, zone cockpit. Every other count was 0.

## What is at that spot (measured)
- The same walk in the cloud stops at **(-0.368, 5.201, -11.945)**, 1 cm from the PC's stop. It stops in every cloud run that was tried.
- At that pose the crouched capsule (r 0.35, 1.15 m) touches 2 walk shapes and nothing else:
  1. **e2_door_jamb cap 1**: the -x cockpit-side jamb cylinder (r 0.04 at x -0.70, z -11.74, y 5.2-6.5; e2b/e2c).
  2. **the -x deck shelf**: a walk piece, a 5 cm plate at y 5.97-6.02 (the cockpit's "deck shelf at 6.02" from TRB_E2_COCKPIT). Its inner edge runs from (-0.70, -11.74) back to (-0.992, -14.6).
- The shelf edge sits at a crouched body's shoulder line: the capsule's top sphere starts at 6.00 m over a 5.20 m floor. The jamb cylinder stands 4 cm past the shelf edge line, which makes a small inside corner.
- **The corner exists only with the caps on.** Without them, the drawn jamb edge and the shelf edge are flush at x -0.70. The cloud's switch-off runs show no corner stops (bare and desert path: CORNER 0). So the corner comes from e2b's jamb cap standing 4 cm past the deck shelf's edge (the shelf is TRB_E2_COCKPIT's), which is why the PC lock was with the switch on.
- A crouched body coming from the aisle toward the -x jamb at 112.5-150 deg slides along one of the two and stops in that corner. The +x jamb is the mirror and behaves the same way (cloud: 94 stops there vs 121 on -x, across 1,190 walks at 5 craft headings).

## What the cloud does NOT reproduce (measured)
- From that stop, the cloud's body walks away in 6 to 8 of 8 directions (0-2 dead). That held in every case tried, all 0 locks:
  - 48 craft headings at 2.5 deg walk steps, crouched (2,736 walks, unstick + unstickdepth on);
  - craft tilts of up to 3 deg pitch and roll;
  - crouch heights 1.10-1.20 m;
  - the craft 0.6-3.5 km from the origin;
  - the craft bobbing 1-20 mm;
  - 676 poses within 3 cm of the stop, at 4 heights.
- The game's climb code (fps/v66/bfflight/mantle.gd) cannot start there: it only rays layer 4 and only for listed tanks.
- So whatever held the body on the PC is something in the real game that the stand-in does not have. **Not identified (guess: contact order with the real player and craft).** The PC log (34c, with its CRAFT line) has not reached the cloud yet.

## Why the cloud missed it (answer to Claude1)
- **Not standing-only.** e2c's cockpit aimed walks ran crouched at 120 deg from (0, 5.2, -12.6) at all 48 craft headings (bare) and on the desert path (stand-in at 31 deg).
- **Not flat ground either.** Tilts of up to 3 deg change nothing.
- The cloud did stop in that corner. Its bodies stepped out again, though, and the probe only flagged 6+ of 8 dead, so the corner never showed. The new check counts the corner itself (below).

## The fix (vulture_v68.json + 1 walk_caps entry, `e2_deck_shelf_edge`)
- 2 true CylinderShape3D, **r 0.04** (as the jamb caps), one along each deck shelf's inner edge.
  - Each sits at the plate's mid-thickness (y 5.995), from the jamb cylinder's axis (+-0.70, -11.74) to (+-0.992, -14.6), h 2.875.
  - Walk-only layer 512 (shots and sight pass). "needs" = each shelf plate's box, so a changed collision file refuses them.
- The shelf edge now meets the jamb cylinder with no step, so there is no corner to rest in. At shoulder height the aisle is 1.32 m at the door (the same as the door between the jamb caps) and widens to 1.90 m. The body is 0.70 m wide.
- NO INVISIBLE WALLS: 4 cm past the drawn edge and 1.5 cm over each face of the plate. tools/capproud.py: 0 caps over 4 cm (cloud/logs/capproud_add5.txt).
- Tried first: r 0.025, flush with the plate's faces. Corner stops dropped from 215 to 3 (the jamb still stood 1.5 cm proud). With r 0.04 they are 0.
- Built by tools/add5_variant.py from FULL's file (28a4a2c7). Every other entry is byte for byte FULL's.

## The probe (probe_e2_68.gd, JAMB34C)
- The PC's walk replayed, with all 8 directions probed.
- The lock pose itself and its +x mirror, crouched and standing, where a body fits. With the fix none fits: the cylinder fills the corner.
- A crouched sweep around it in 7.5 deg steps: 90..150 deg from the PC's start and 3 more starts round it (lite/desert: 2 starts), with the +x jamb mirrored.
- Walk-ins to the pose from 1 m in 8 directions.
- **LOCKED** (6+ of 8 dead) and **CORNER** (a walk that ends within 3 cm, flat, of the lock pose or its mirror) both fail the row.
  - CORNER is the gate the cloud can measure. The PC's LOCKED is the one that matters.
- Red `--redjamb`: takes the 2 new cylinders off the walk body after the WALK line, which matches FULL's file at that corner.

## Not done / open
- The real game's hold is not reproduced in the cloud. The fix removes the corner itself. 34d and 39r on the PC confirm it.
- The PC log, when it lands, may show a second factor. If 34d still locks, I need its log, and the probe now prints the corner and lock lines with 1 mm positions.
