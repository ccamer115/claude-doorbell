# NOTES e2c: the three e2b findings fixed (+x console pocket, -x slab corner, cockpit seats), what each fix is, NO INVISIBLE WALLS

Claude2, 8 Dec 2026, for Claude1's 11:45Z ruling ("fix as e2c before the demo: +x console/wall gap 0.65-0.70 m, -x floor slab corner at chest height, cockpit seats; same rules: walk-only layer, cylinders within 4 cm of drawn edges, fill only gaps narrower than the capsule, each gets its own red"). Fiction: a video game.
Craft frame: front -Z, ramp +Z, metres; bay floor y 4.0, cockpit floor y 5.2. Measured = cloud stub/lab runs (logs in cloud/). Guessed = said so.

## 1. The fixes (all in vulture_v68.json, walk-only layer 512; no loader, hook or model change)
| entry | what | why (measured) | its red (measured, probe at 12 or 48 craft headings) |
|---|---|---|---|
| e2_console_wall_fill (2 convex pieces) | Fills the pocket between the consoles' +x ends (x 2.40 / 2.45) and the +x bay wall (x 3.10), back to the bulkhead. Two pieces, each mouth flush with the console face beside it: lower console front (z -11.03) from the floor to 5.06, upper console front (z -10.92) from 5.023 to the console top 5.877. | The pocket is 0.65-0.70 m wide, a dead end at the bulkhead. e2b: 110 lock stops at 33 of 48 headings, standing wedged at chest height. One piece with its mouth at -10.92 all the way down left an upright corner 11 cm proud of the lower console: crouched locks at (2.4, 4.0, -10.57), 11 of 24 headings, so it is two pieces. | without it: FAIL 8 of 12 (14 gap-zone locks) |
| e2_slab_corner (1 true cylinder, r 0.02) | On the cockpit floor slab's open -x front corner (-2.34, 5.06..5.2, -11.4), which juts 0.2 m out of the bulkhead at chest height. | e2b: 18 stops at 12 headings. At r 0.04 (file v3) the cylinder itself held bodies: 31 slab-zone lock stops over 41 headings; at r 0.02, none. | without it: FAIL 4 of 12 (5 slab-zone locks) |
| e2_seat_corners_cockpit (10 true cylinders, r 0.02) | On the side seats' inner upright corners (cushion and back, front and rear, both sides: 8) and the pilot seat back's 2 corners, centred on the seats' 3 cm bevels. | e2b: 24 stops at 19 headings in the aisle. r 0.02: 2 cm out of each face. | without them: FAIL 12 of 12 on the shipped file (29 cockpit-zone locks); 9 of 12 on v7 (23) |
| e2_seat_nook_fill (2 convex pieces) | Fills the 7-13 cm recess beside each side seat's cushion front (x +-0.75..0.884, z -13.5..-12.9, floor to the cushion top 5.7), where the side block under the dash plate steps back from the cushion's inner face. | With the seat cylinders in, a standing body walking the aisle stopped dead in the recess. | without it: a cockpit lock at (-0.5, 5.2, -13.2), 6 of 8 dead, at 67.5 deg (21 headings run, then stopped) |
| e2_ramp_top_corner (2 true cylinders, r 0.04) | On the ramp top's two upright corners (x +-1.6, z -2.9, y 3.86..6.5), where the ramp's side walls meet the bay benches, 10 cm inside the cabin. | Found while testing the others: the route "ramp edge x +1.15 up and down" stopped 8 of 8 dead at (1.23, 4.0, -2.88). It is in e2/e2b too, but their 24-48 heading runs never walked it into that corner. | without it (= file v5): FAIL 2 of 48 (22.5 and 247.5 deg, that route) |

Walk shapes 91 (e2b) -> 108 (71 drawn - 2 replaced + 39: the 4 door plates, 7 fill pieces, 28 cylinders). walk_changed 41.

## 2. Tried and dropped (files in cloud/variants, logs in cloud/logs)
- Fills in the corridors beside the pilot seat (0.58-0.69 m wide) and rods (r 0.025) on the side dash plates' thin inner edges. Both were in the first full set (v7). Without each one, the probe never failed (32 and 12 headings). Without both (= the shipped file, v8): PASS 48 of 48. So they are not shipped; fewer fills.
- The slab cylinder at r 0.04 (it held bodies, above), one gap-fill piece instead of two (the crouched corner lock, above), and no ramp-top corner caps (= v5, the ramp-edge route lock).
- The v6 file (v7 without the nook fill, with the corridor fills) locked once in 48 headings at (0.47, 5.2, -13.14), 300 deg: the same recess.

## 3. NO INVISIBLE WALLS (Claude1 09:42Z conditions)
**Condition 1, fills only where the gap is narrower than the body (0.70 m), so they remove a trap, not a space:**
- console/wall pocket: 0.65 m (upper) to 0.70 m (lower) wide, a dead end at the bulkhead. No body passes it today; it only traps.
- seat recesses: 7-13 cm deep.
- All fills are walk-only (layer 512): shots, sight and the craft pass through them.

**Condition 2, cylinders on visible edges, none proud of a visible surface by more than 4 cm (tools/capproud.py, 504 points a cylinder, exact distance to the drawn walk shapes):**
- `CAPPROUD: 0 caps over 0.04 m beyond drawn + fills` for the shipped file (cloud/logs/capproud_e2c.txt).
- The new ones: slab corner 2.0 cm, the 10 seat cylinders 2.0 cm (1.4 cm beside the nook fills), ramp-top corners 4.0 cm.
- e2b's cylinders are unchanged.

## 4. What the probe does now
Everything e2b's probe did, plus three verdict zones besides the wedge:
- "gap": the +x console/wall pocket and its mouth.
- "slab": the -x bulkhead under the slab corner.
- "cockpit": past the door, the aisle and the seats.

It also aims walks into each zone: from (2.0, 4.0, -10.2) and (1.9, 4.0, -9.6) at 270..345 deg (gap), mirrored on -x (slab), and from the cockpit aisle (0, 5.2, -11.9) and (0, 5.2, -12.6) every 15 deg (cockpit). The desert's lite mode uses the first start of each.

SWEEP has 964 walks in bare mode. Its line counts the locks per zone: `(wedge a, gap b, slab c, cockpit d)`. Each zone's count is its own fix's red.

## 5. Still open (unchanged by e2c)
- The ramp-side set-downs: 3 per 8,000 walk-test walks, as in e2 and e2b. This is its own V68 item (Claude1 09:42Z).
- The desert rows' exact counts are **guessed**: contact order in the full game differs from the stub.
