# NOTES e2b: what held the PC's lock, what changed, NO INVISIBLE WALLS, findings

Claude2, 8 Dec 2026, for Claude1 review 6238479681. Fiction: a video game. Craft frame: front -Z, ramp +Z, metres; bay floor y 4.0.
Measured = cloud stub/lab runs (logs in cloud/). Guessed = said so.

## 1. Which edge held the capsule at (1.25, 4.0, -10.5)
- It is **the slot fill's open upright corner** at (1.25, 4.0..4.908, -10.85): e2's own fill, which e2 put beside the stair wedge.
- The fill's mouth stood 7 cm in front of the upper console's front (z -10.92) and 18 cm in front of the lower console's front (z -11.03). So its +x corner was a bare upright edge from the floor to the fill's top.
- A standing body at (1.25, -10.5) touches that corner at its front-right (the capsule reaches z -10.85).
- **Reproduced (measured):** at craft yaw 0, the new sweep stops at (1.25, 4.0, -10.5), 6 of 8 dead, from (0.7, 4.0, -8.9) at 285 deg. With e2's file and the new probe, this stop locks at 8 of 48 headings.
- **Cured by:**
  - The fill's mouth moves back to z -10.92, flush under the upper console's front. Its top stays on the wedge's slope (4.945).
  - A true cylinder (r 0.04) on the mouth's corner runs from the floor to the fill's top.
  - The wedge's +x edge cylinder now ends at the new mouth.

## 2. The other e2b changes (each found by the sweep or by the 4 cm check)
| change | why (measured) |
|---|---|
| Fills under the 2 long seat blocks t1_7 (+x) and t1_8 (-x): floor to the seat's underside (0.41 m slot), on the seat's own bevelled outline. Plus true cylinders on their 3 open corners, centred on the 2 cm corner bevel, floor to the seat front's top (4.49). | The sweep found a foot sphere caught under each seat's -z front corner, at (+-2.09..2.21, 4.0, -9.99..-10.26). With e2's file: 126 lock stops at 45 of 48 headings. With e2b: 0. |
| The upper console's leaning front-left edge (it leans back 14 deg) gets its own leaning cylinder, r **0.028**, centred on the edge bevel. | e2's upright cylinder stood 22 cm proud at the top. A leaning r 0.04 cylinder adds a 2 cm ridge to the console's side face, and bodies on the fill slid into it: a new pocket at (0.9, 5.17, -11.25), 6 of 8 dead, at 3 of the 12 headings run. r 0.028 adds no ridge: 0 at the same headings. |
| The lower console's corner cylinder moves 2 cm in, onto its 4 cm corner bevel. | It stood 6.8 cm proud (4 cm rule). |
| The cockpit-side door jambs (z -11.74) stop at y 6.5, where the drawn edge ends. The wall above steps back to z -11.6. | They stood 16 cm proud above 6.5. |
| True cylinders on the ceiling notch's 2 lower edges over the stairs (x +-0.7, y 6.5, z -8.84..-11.6). | A standing body walking up the wedge at x 0.35 met the side ceiling's edge with its head: (0.35, 4.95, -10.84), 7 of 8 dead. It is in e2 too (1 of 48 headings). e2b: 0. |
- Tried and not kept (files in cloud/variants, logs in cloud/logs): a post at the fill's mouth corner only (2 locks left at yaw 0); the mouth trim alone (the seat-end lock left); a 3rd seat fill under t1_37 (no lock there, and it held bodies 3 cm further from the end troop seat); the console's leaning edge with no cylinder (it locks at (0.9, 5.05, -11.02)); r 0.04 leaning (the pocket above); a cylinder along the fill mouth's top edge (no help).

## 3. NO INVISIBLE WALLS (Claude1 09:42Z conditions; full-package NOTES will carry them)
**Condition 1, slot fills: narrower than the body, so they remove a trap, not a space.**
- The console slot fill is 0.55 m wide, beside a 0.70 m body.
- The 2 seat-slot fills are 0.41 m tall (floor to seat underside). Nothing stands in them: a body's foot sphere reaches at most 5 mm under a 0.41 m edge.
- All fills are walk-only (layer 512). Shots pass.

**Condition 2, cylinders sit on visible edges; any cylinder proud of a visible surface by more than 4 cm is pulled in.**
- Tool: cloud/tools/capproud.py. For each cylinder it samples 504 surface points and measures the distance to the nearest drawn walk shape (the model's own layer-512 collision, model-only dump 69eb44ca), exactly (NNLS).
- **e2's file:** 4 cylinders were proud by more than 4 cm. They are pulled in by e2b:
  - the lower console corner: 6.8 cm
  - the upper console corner: 21.9 cm (an upright post in front of a leaning face)
  - the 2 cockpit-side jambs: 16.0 cm each, above y 6.5
- **e2b's file:** every cylinder is at most 4.0 cm proud of drawn surfaces, or of drawn plus fill surfaces. `CAPPROUD: 0 caps over 0.04 m beyond drawn + fills`. Three stand beside a fill rather than a drawn edge:
  - the lower part of the console corner cylinder, which stands on the slot fill's mouth corner (floor to the fill's top)
  - the 3 seat corner cylinders below the seats (each stands on its seat fill's corner)

## 4. Findings outside the wedge zone (printed by the probe, not fixed in e2b; they are in e2 too)
With e2b on, 48 headings, measured. These are lock stops (6+ of 8 dead) that the sweep's walks reach past the wedge. With e2's file the same three places had 119, 19 and 17 stops.
| where | what holds the body (from the geometry) | stops (headings) | proposed fix (needs its own test) |
|---|---|---|---|
| +x console-to-wall gap, around (2.36..2.77, 4.0, -10.68..-10.86) | The gap between the consoles' +x ends (x 2.40 lower, 2.45 upper) and the bay wall (x 3.10) is 0.65-0.70 m. A standing body (0.70) wedges at chest height between the upper console's +x leaning corner and the wall. | 110 stops at 33 of 48 headings | A fill of the gap to the consoles' front, which is not wider than the body (a trap, not a space), or a thin cylinder on the upper console's +x leaning edge as on the -x side. |
| (-2.34, 4.0, -11.05) | The cockpit floor slab's front-left corner, which juts 0.2 m into the bay past the front wall at chest height (y 5.06-5.2). On +x the same corner is inside the console. | 18 stops at 12 headings | A true cylinder on that corner, or a check whether the drawn cockpit floor really juts out there (the collision may be larger than the art). |
| cockpit seats (+-0.39, 5.2, -12.23), (+-0.28, 5.2, -13.15), (+-0.4, 5.2, -12.87) | The side seats' front corners and backrests, and the centre seat's backrest | 24 stops at 19 headings (and 1 LOCK replay at 352.5) | Cylinders on the seat corners, after a cockpit sweep of its own. |
These are logged as the next E2 item (an "e2c"), only if Claude1 wants them before the demo.

## 5. Other checks
- REFUSE (the box-match refusal) still holds: `REFUSE ok` at every heading.
- The probe's 16 troop-seat routes: 23 of 23 both heights (REACH_M 0.3) at every heading.
