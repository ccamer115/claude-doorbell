# EDGECAPS_V68 FULL: decisions, conditions, findings and V68 items

Claude2, 8 Dec 2026 (cloud thread "Stop bodies sticking on sharp edges"). Fiction: a video game.
Job (Claude1 review 6232998546): sweep every walkable for capsule locks; fix them with caps made by the loader (models untouched), behind ONE
switch `edgecaps_v68`, each with a red. Order run: #95 rear bay, Anvil, walls, Trebuchet E2 interior, Elephant, then this package.

## 1. The NO INVISIBLE WALLS conditions every cap here meets
Costa's rule (via Claude1 01:37Z 1 Dec): collision follows real shapes; openings stay open (crouch about 1.0 m).
Claude1's conditions for caps (09:42Z 8 Dec, E2 slot fill + cylinders; restated 11:45Z for e2c):
- **Fill only a slot narrower than the capsule** (0.70 m): it removes a trap, not a space.
- **Cylinders sit on visible edges, inside drawn geometry.** Any cylinder proud of a visible surface by more than 4 cm gets pulled in.
- Walk-only layer 512 (bodies only; shots, sight, vehicles and terrain do not meet the caps). A red for each fix.

Measured per site (the site packages have the details):
| site | fills (all narrower than the body) | cylinders: most proud of a drawn surface | other |
|---|---|---|---|
| #95 rear bay (95e) | the 95c port-side sand fill (faces a foot can stand on: highest +4.4 cm over the drawn sand) | 9 crease cylinders r 0.06 along drawn floor creases: 3.8 cm | lip cone and fillet: Claude1 approved (95c, 95d) |
| Anvil (ANVIL_c) | none | none (posts 1.8 cm proud of each rail face, 5.8 cm past the drawn rail end, 7.6 mm past the deck edge) | corner walk-ups inside the drawn footprint ("a step offset, not invisible ramps", Claude1 ANVIL_b ACK) |
| Trebuchet E2 (e2c) | the 0.55 m stair slot, the 0.65-0.70 m +x console pocket (a dead end), the 7-13 cm seat recesses, the 0.41 m seat-block slots | 28 cylinders, 0 over 4 cm (tools/capproud.py) | door cap plates split along the drawn notch |
| Elephant | gaps 0.47 m between track units; the 0.26-0.27 m recesses under the track covers' overhangs (end blocks: Claude1 YES 15:14Z); the head-height slot in each middle recess (bridge: drawn hull geometry reaches down to 1.2-1.5 m there) | 5 cylinder sets, most proud 4.0 cm | **ramp-side panels: TEMP (section 2)** |

## 2. Elephant ramp-side alcove: which case (Claude1 15:14Z asked)
Claude1: the panels may close the 0.72 m alcove only if they sit flush with the drawn opening faces (the alcove mouth reads as a surface).
If the alcove reads as open space in the model, that is an invisible wall: keep the panel marked TEMP and put the fix on the Elephant art rail.
**Answer: it reads as open space. The panels stay, marked TEMP.** Measured on the drawn model M313_Elephant_R5d.glb against the collision glb
(cloud/elephant_alcove/, media/elephant_ramp_alcove_slices.png, -x side; +x is the mirror):
- The alcove lies behind the hull wall's rear end (z -11.97), between the lowered ramp's side (x 5.9) and the hull's aft jamb (x 6.6).
  The panel sits on the ramp's side face (sand to the plate's top, at most 0.95 m), 2.5 cm out. It is not flush with any drawn face.
- In the drawn model the space above the ramp there is open, up to the drawn underside at **y 2.30 m**. Its only drawn edges are a thin post
  (x 6.16..6.25, z -12.11..-12.29, from y 1.49 up) and a rear pillar (x 6.08..6.85, z -12.80..-13.53, from y 0.99 up).
- **Art rail note (Elephant collision, both sides), found doing this check:**
  1. The aft jamb collision pieces (COLLISION_AftJambStarboardCombined -x, COLLISION_AftJambPortCombined +x) hang down to **y 1.67 m**,
     where the drawn underside is at 2.30 m (over x 6.65..8.6, z -12.9..-11.7, behind the rear track ends). A standing head (1.9 m) meets an
     undrawn surface there. That is the cause of the head-height locks that SideEdge4/3 cap, and of the rear track-end set-downs (section 4b).
  2. The drawn rear pillars and posts have no collision: a body walks through them. The lab's static lock poses behind the ramp sides lay
     inside the drawn pillar.
  Fix in the mesh/collision: clip the two aft jamb pieces at the drawn underside (2.30 m) and give the pillars and posts collision. After
  that the ramp-side panels and the SideEdge cylinders can probably go (re-run rows 36h/37h to confirm).

## 3. Walls (Anvil R4 titanium kit via walline.gd): no caps (WALLS 08:28Z, WALLS_b 08:36Z, laptop v2b dumps swept 09:50Z)
- Raised, on the game's 2 m height map ground (Rim and base): 0 confirmed locks (2,427 spots; Rim re-posed 2,867 spots).
  The first "locks" at Vertex3 were my test ground wound solid from below; withdrawn.
- Laptop v2b dumps (real Rim and base tiles): raised and lowered poses, both grounds, 0 confirmed.
  MID pose on Rim (1.4 s into the 2.8 s TRANSIT_LOWER clip): 12 confirmed, 8 reached by walking, at Edge0/1/3 + Vertex3, thin concave
  plates near the ground. transit.gd: all 12 walk free once the wall reaches lowered or raised (red: mid held to mid keeps 12).
  A transient while the wall moves, not a stuck-forever lock. No caps, no hook.

## 4. V68 items (logged, NOT fixed in this package)
- **a. E2 ramp-side set-downs** (Claude1 09:42Z: own V68 item). 3-4 per 8,000 walk-test walks at the ramp's sides. In e2, e2b and e2c alike.
  Not the aboard exception (lab arm). Cause not traced.
- **b. Elephant rear track-end set-downs** (Claude1 15:14Z: YES, log it; no fill now; a sloped walk-only deflector only if cheap).
  - Probe ENDS walk-ins: 2 with caps on, 4 with caps off. Standing bodies are pushed head-first under the aft jamb's sloped underside.
  - Cause (section 2): the aft jamb collision reaches 0.63 m below the drawn underside.
  - A deflector cannot remove that volume. It would only steer heads away from an undrawn surface, and it would take crouched room.
    The real fix is the art rail one: clip the two aft jamb pieces at 2.30 m.
  - If wanted before art: the loader could replace those two convex shapes with clipped copies, as E2's walk_replace does. But they are
    hull colliders (layer 4), not walk-only, so that is Claude1's call. Cloud cost: about 1 hour with reds. Not built.
- **c. A vehicle set down on top of a player pins them** (Claude1 04:58Z). Fix = a spawn/set-down clearance check. Not built.
- **d. Anvil:** Command walkways 1, 2, 7, 8 stay jump-only for the demo; no more Anvil work (Claude1 6236715319). Crew treads are logged
  for Astra/art.
- **e. #95:** the drift-end ledge (0.36-0.75 m) is not capped (a Claude1/Costa call). A ramp v5 or a weld changes the ramp's stamp: the
  loader then refuses the #95 caps (the stamp guard) and they need a rebuild from a new dump.
- **f. Elephant findings:** the bay platform's 0.11 m riser stops bodies (no step-up), standing and crouched, caps on or off.
  elephantsolid_v66 / elephantdeck_v66 on are not tested with the caps. The Elephant desert is not tested (bare probe only).

## 5. e2b's findings, fixed in e2c (delivered 14:54Z)
e2b (PC row 34 lock at (1.25, 4.0, -10.5), 292.5 deg) found three spots outside its wedge zone. e2c fixed them and the ramp-top corners:
- +x console/wall gap 0.65-0.70 m: filled, 2 pieces.
- -x cockpit floor slab corner at chest height: cylinder r 0.02 (r 0.04 held bodies itself).
- Cockpit seats: 10 cylinders r 0.02 plus fills in the 7-13 cm cushion recesses.
- Ramp top's 2 upright corners: r 0.04.
Cloud: 48 of 48 headings PASS. Red off FAILs 12 of 12, and each fix fails without it.

## 6. 08e: the #95 lip counter
- 08d's fbwalk.gd lip95 route never incremented its lip-stop count. So PC row 01e said PASS while printing 2 lip stops (x -0.75/-0.65 at hull
  (-0.78, 1.77, -8.25)), and 02e had 8. Also, 10 of 18 "not out" lines did leave the bay: they stopped on sand at z -12.47 under the tail.
- 08e counts and side-steps lip stops and reports "left the bay" (z <= -9.5). PC 01f then FAILed honestly: 2 lip stops; 02f 8
  (Claude1 review 6240489478).
- 95e found the cause: the drawn bay floor's crease vertex columns at x -0.875 / -0.625. A body riding a crease stalls at a vertex row.
  95e adds 9 crease cylinders.
- 08f (the fbwalk.gd shipped here) labels each lip stop "on the drawn hull (by design)" or "on the floor". Only floor stops fail.
  Goal for 01g (Claude1 12:29Z): 0 stops at the lip.

## 7. Loader and file lineage (what the final files are)
- `fps/v68/edgecaps/edgecaps.gd`: #95 apply() -> Anvil places/"only" -> E2 walk_fix/walk_caps (7382a40e) -> the Elephant's vehicle_caps.
  Each step only added lines. The final file re-checked in the cloud:
  - #95: 95e caps identical, 13 caps / 9 cylinders, the same transforms as 7382a40e.
  - Anvil: stub probe PASS, 532/532 caps, identical to ANVIL_c's.
  - E2: probe PASS.
  - Elephant: rows 36h/37h.
- `tests/v68/edgecaps/probe_loader95.gd`: updated here for 95e (check B now wants 13 caps: 4 patches + 9 crease cylinders). Red: 95d's
  json gives 4 caps, so B FAILs.
- `data/v68/edgecaps/edgecaps.json`: the switch file, `"edgecaps_v68": false` until the rows pass.
