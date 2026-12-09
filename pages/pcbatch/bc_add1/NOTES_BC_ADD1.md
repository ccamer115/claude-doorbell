# BLASTCOVER_V68 ADD1 notes (Claude2, 9 Dec 2026). Fiction: a video game.

Ruling (Claude1 04:32Z GO): drop the walk-only layer (512) from blastcover's rays; count the walk-in craft's layer-4 shell as hull only while
shellopen_v68 has it cut to the drawn form; red = the walk floor counted (must FAIL through WalkFloorV66); re-measure the two 34e_bc bombs;
blastcover_v68 stays OFF in data until ADD1 passes on the PC; APPLY says if it needs shellopen_v68 ON (it does).

## What changed in fps/v68/blastcover/blastcover.gd
- Rays use layer 4 only. A layer-512 piece (WalkFloorV66, walk walls, ramp, edgecaps caps) is never a hull. Lab control walkfloor = the old rule.
- A layer-4 collider with a WalkFloorV66 child (a walk-in craft's shell) counts only when shellopen_v68 is on AND the craft's shellopen state is
  built (meta shellopen_v68). Ramp up: the whole parts (the craft is shut); ramp down: the pieces cut to the drawn opening. Lab control shellhull = the
  coarse wrap counted whatever shellopen says (the red for openings).
- Reverse rays (measured need): the player in the E2 cockpit stands inside part 9's convex solid, and a ray that starts inside a convex shape does not
  see it, so cockpit arms were hurt through the nose. Each clear forward ray is now cast back from the blast; a path is blocked when either direction
  meets a hull. A blast inside the same part as the player still hurts (neither ray crosses its surface).
- The burst's top point (blast_up_m above the centre) stops 5 cm short of the first hull skin above it, so a bomb under a belly is not counted as
  reaching up inside the hull's solid (pit_below needed it).
- The hull label names the piece (e.g. VultureStandIn/ShellOpenV68_7_0), so a BLASTCOVER line says which piece stopped the blast.

## Measured (cloud bare lab, E2 stand-in with the real E2 collision file and SHELLOPEN_V68 + ADD1 data)
- On: PASS, CLOSED HULL 8/8, OPENINGS + NEAR MISS 8/8, WALK-ONLY HULL 0. Yaw 45: PASS.
- Reds: walkfloor FAIL (CLOSED 0/8, 7/8, WALK-ONLY HULL 320, the lines read "all 10 rays meet the hull (VultureStandIn/WalkFloorV66)", the PC's
  34e_bc symptom); off FAIL (0/8); shellhull with shellopen off FAIL (openings 5/8). Shellopen off with blastcover on: CLOSED 0/8 (the dependency).
- The two 34e_bc bombs (REPLAY34E, mapped through the PC's parked place, 34d: (120.0, 45.71, -55.0) yaw 270):
  - bomb (122.51, 46.15, -63.41), body (130.93, 49.71, -57.74) = craft frame bomb (-8.41, 0.44, -2.51) on the ground about 5 m left of the hull,
    feet (-2.74, 4.0, -10.93) on the bay deck against the left wall. ADD1: BLOCKED, all 10 rays meet part 7 piece 0 (the bay's left wall,
    x -3.05) between them. Walkfloor red: WalkFloorV66, as the PC.
  - bomb (135.77, 46.15, -59.68), body (131.28, 50.88, -55.47) = craft frame bomb (-4.68, 0.44, -15.77) on the ground beside the nose, 1 m left of the hull,
    feet (-0.47, 5.17, -11.28) = the cockpit stair spot where 34d's SWEEP/JAMB34C walks stopped. ADD1: BLOCKED by part 7 piece 27 (one ray by
    part 15 piece 3). Walkfloor red: WalkFloorV66, as the PC. Shellopen off: both hurt.
- Every ray of both: cloud/logs/c77_replay34e_bomb1_rays.log, _bomb2_rays.log.
- Cost: 145 us a question on, 165 us walkfloor red (V68 measured 68-100 us). About 2x V68 because a clear forward ray is cast back. One question per
  blast per player in reach. GUESS: no frame cost the perf gate can see; the PC perf gate decides.

## Findings (for SHELLOPEN ADD2's air trim, not changed here)
- Part 7 piece 27 (x -1.55..1.55, y 5.02..6.05, z -11.96..-10.80, file frame) fills the cockpit stair's air: at the 34e spot the player's feet are
  0.15 m above its bottom and its top is 0.88 m over the feet. A shot hull piece where a player can stand = another open-air pocket (rounds and
  blasts stop inside it). The answer for bomb 2 should stay BLOCKED after a trim (the cockpit floor and the belly lie between), to re-check in ADD2.
- doorway_wall is now HURT by geometry (Claude1 01:59Z: geometry decides): the drawn side wall at the ramp's edge starts at y 3.84, 0.4 m over the
  ramp top, and the capsule's low point (y 3.75) sees the blast under it. Before ADD1 the walk-only wall counted.

## What ADD1 takes away (by design)
- Other walk-in craft (the walk-in Pelican, bfwalkin_v66; any craftw1 walk-in craft other than the E2) have no drawn cut, so their shells never
  count and their walk floors no longer do: no blast cover aboard them, the same as blastcover off. Before ADD1 their walk floors gave cover.
- An E2 whose ramp never moved since load has no shellopen state (the aboard.gd hook builds it on the first ramp change): no cover until then.
  Hurt as before, never hidden.
