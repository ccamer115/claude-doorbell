# SHELLOPEN_V68 ADD1: side pods 22/23 + the lowered ramp plate
Claude2, 9 Dec 2026. Claude1 03:08Z 9 Dec. Fiction: a video game. Measured = run or computed here; GUESS = not measured.

## 1. Side pods (parts 22/23, HULL)
- Measured (5 cm voxels, the drawn E2 posed ramp-down): each pod part is 152.64 m3; 98.5 m3 of it is open air joined to the outside and at least
  5 cm from any drawn face. It stopped 4 rear lines (rifle + plasma = 8) aimed at a player in the ramp mouth (SHELLOPEN's 870/874 + OTHER SHELL 8).
- Cut (cuts in the data file's "cuts": P22_* / P23_*): the slab under each engine pod (|x| >= 3.75, y 5.75-7.10, z -0.6..9.9), two inner boxes by
  the rear (|x| <= 3.55 / 3.75, y <= 4.6 / 4.65, z >= 7.6 / 8.3), and a 3-face cut that follows the drawn rear chamfer (faces 6091-6093 moved
  6 / 6 / 8 cm into the air). Every cut region holds no voxel near a drawn face. 12 pieces per side; 152.64 -> 123.23 m3 (29.41 m3 out per side).
- Swapped like SHELLOPEN's other parts: while the ramp is down. Ramp up: the whole parts again (RAMP UP = SHUT 135 of 135 holds).
- Measured: PODS 8 of 8 reach the player (red nopods 0 of 8); MOUTH 874/874 rifle and plasma, OTHER SHELL 0 (was 870 and 8); NEW HOLES 0.
- Still in the pieces (measured): about 69 m3 of open air per side, mostly the space round the engine pod (37 m3, y 5.05-7.75), the strip between
  the pod and the fuselage above y 4.65 (15 m3) and the gear well (9 m3). Convex pieces only follow that with many more shapes; not done here.

## 2. The lowered ramp plate
- Ramp down, SHELLOPEN switched part 4 (the shut ramp) off and nothing took rounds at the lowered plate: from under or beside it, 288 of 324
  lines went through (switch off) / 292 (red noplate).
- Built: part 4 carried by the drawn RAMP mesh's rest -> open motion (rigid fit, residual 0.0 mm; 23.6 deg), as the game's own shut-ramp collider,
  plus the 20 drawn details part 4 leaves out (18 cross cleats 4 cm tall, 2 side rails), each as drawn: 21 shapes, the data file's "add" list.
  ON while the ramp is down (same switch, same clip-midpoint timing), OFF with it up (part 4 back). Each shape copies part 4's transform and
  damage zone (dmgzone_v66): airdmg zone_of() gives the hull's zone, the craft takes the damage (Rule 21, no immunity).
- Measured (so_plate_68.json: 324 lines from 54 shooters under / beside / behind the lowered ramp, 144 lines at the shut ramp from 24 shooters;
  every line's first drawn hit is the RAMP mesh, solid = 4 parallel lines 5 cm off hit it first too):
  DOWN: through 0 of 324; 296 stopped at the plate (293 by the plate shapes, all with part 4's zone); 28 stopped earlier by SHELLOPEN's part 7
  pieces under the ramp hinge (up to 1.13 m before the drawn plate). UP: through 0 of 144.
- A 2.5 cm and a 1 cm inset were tried first: 122 and 8 lines through (grazing lines and the cleats); the inset was dropped (part 4 is already
  the game's collider for this plate shut; the cleats and rails are as drawn).

## 3. Findings (not changed here)
- Ramp up: all 144 lines at the shut ramp from below are stopped EARLY by part 8 (136) and part 7 (8), up to 1.87 m below the drawn ramp: the
  under-tail wrap hangs below the closed ramp (mostly seen in flight). Ramp down: the part 7 pieces under the hinge stop 28 lines up to 1.13 m early.
- E2 walk A/B (bare, edgecaps probe in the lab tree): shell shut = ADD0 line for line; shell cut = PASS, one cockpit JAMB34C walk 1 -> 2 of 8 dead
  (no lock; deterministic: a re-run gives the same). Shape count on the craft while the ramp is down: 88 pieces + 21 plate shapes (was 64).

## GUESS
- so66 (desert) passes as so61: the real ramp clip drives the same ramp() call (SHELLOPEN's design); the PC row decides.
