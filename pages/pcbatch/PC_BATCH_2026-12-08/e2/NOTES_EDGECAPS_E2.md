# EDGECAPS_V68 E2: the Trebuchet E2 interior (notes)

Claude2, cloud thread "Stop bodies sticking on sharp edges", 8 Dec 2026. Fiction: a video game. Claude1 review 6232998546 (sweep every walkable for capsule locks, loader caps, models untouched, one switch `edgecaps_v68`, a red). Order from Claude1 6236715319: walls, then the E2 interior, then the Elephant.

## 1. What the E2's walk floor is
- The Vulture is the Trebuchet E2 (actor id `vulture`). Its walk floor comes from `fps/v66/craftw1/aboard.gd` setup(): the collision file's `walk` list (71 convex pieces, ramp down) becomes one StaticBody3D on the walk-only layer 512.
- The outer shell (31 hull pieces, layer 4) is solid. A body whose feet are inside the walk volume (a walk piece's box, 3.0 m to the sides, 0.2 m below to 2.1 m above) gets a collision exception with the craft, so it walks on the walk floor only.
- Inputs used (from the laptop, hashes checked): aboard.gd a0d51573, loader.gd b5b46e39, craft.json e6cb8ced, `trebuchet_e2-collision.json` 69eb44ca (the V68 fold copy, the file ffx02.json's collisionData reads). Its walk list and walk names are identical to the TRB_E2_SCREENS_c preview. Its hull pieces match the model-only dump of the parked E2 (EDGECAPS_DUMP_E2_model_only) to 1.4 mm.

## 2. How it was tested (cloud, measured)
- **Walk test** (cloud_tests/e2walk.gd) on the dump plus a flat box ground. It uses the aboard rule (mirrors aboard.gd inside()), the player's tick (ptick.gd = the controller's tick: no step-up, snap 0.5 m, 45 deg, r 0.35 m) and the REAL unstick (PT_REAL=1, unstick_v61 + unstickdepth_v68 on). Two heights: standing 1.9 m at 4.5 m/s, crouched 1.15 m at 2.4 m/s.
  - ROUTES: 23 waypoint walks. Ground to ramp, bay, cockpit door and pilot seat, and back. The cockpit aisle, both ramp edges, both bay sides beside the benches, and the 16 troop seats.
  - FAN: every start on a 0.4 m grid over the bay, cockpit, stair wedge, ramp and the ground at the ramp toe walks 1.5 s in 8 directions. About 500 starts and 4,000 walks per height. Every distinct stop is probed in 8 directions: LOCKED = 6 or more of 8 dead (moved under 5 cm in 0.5 s).
- **Probe** (tree/tests/v68/edgecaps/probe_e2_68.gd, bare mode). It uses the REAL aboard.gd with the hook, the REAL loader, edgecaps.gd and the E2 file, on a Vulture stand-in. It runs the same 23 routes, replays the locking walks, walks in from 8 directions, does a refusal check and counts unstick set-downs. It was run at 24 craft headings (every 15 deg) because contact order changes with heading.
- **Edge sweep of the dump** (earlier, without the aboard rule): 3,543 spots, 6 marked, 0 confirmed by lockwalk, 0 by walk-in. That sweep sees the outside of the shell only. The inside needs the aboard rule, so the walk test and the probe are the inside checks.

## 3. What was found (caps off = the game today; measured)
1. **A standing player cannot get through the cockpit door.**
   - The two cap plates over the door (`ceiling_pit_cap_0`, `ceiling_pit_cap_L_0`) are each ONE convex wrap of a plate that has the door's notch in it. The wrap fills the notch's top corners.
   - Routes: standing 20 of 23 (in, out and the cockpit aisle stop at the door, z -11.37). Crouched 23 of 23.
   - The probe shows this at all 24 headings. The cockpit job's own "nothing in the way" check would fail standing for the same reason.
2. **A player locks dead beside the stair wedge on +x**, at (1.05, 4.46, -10.67).
   - The body hangs between the wedge's sharp top side edge and the console (t1_28 / t1_29). The capsule's sphere centre sits level with the edge.
   - Fan: standing 2 LOCKED, crouched 1-3 LOCKED over two runs (one of them walking straight across the wedge top).
   - Probe replays: locked at every heading tried (off: 3-9 of 29 walks lock per heading, 24 of 24 headings).
3. **A player sliding along the wedge's -x side on the bay floor stops dead** at (-1.05, 4.0, -9.8), 8 of 8 dead.
   - This is where the wedge's top edge is 0.35 m up, level with the capsule's sphere centre.
   - Seen at 1 of 24 headings (45 deg), with the switch on or off. The +x lock is the same edge-meets-sphere-centre case.
4. **Not a lock, logged:** the real unstick set bodies down 3-4 times per fan run (about 8,000 walks), in every arm (caps off and on alike).
   - Where (craft frame): the ramp's side edges at (+-1.05..1.25, 2.7, 1.3..1.45), and the ground beside the ramp at (1.9, 0, 3.45) and (-1.9, 0, 6.35). See section 6.

## 4. The fix (edgecaps_v68; data/v68/edgecaps/vulture_v68.json through edgecaps.gd walk_fix() and walk_caps(); two hook lines in aboard.gd)
Everything goes on the walk body (walk-only layer 512, as every walk piece): shots pass, nothing drawn changes, no model or data file is edited.
- **Door (walk_replace, walk_fix):** each cap plate is replaced by 2 pieces in the plate's own plane (z -11.62):
  - a header over the door: x 0..+-0.7, y 7.25..7.575, the door's drawn top;
  - the plate beside the door (x beyond +-0.7).

  The door is now open to its drawn top, 2.05 m.
- **Slot fill (walk_add `e2_console_slot_fill`, walk_fix):** the slot between the wedge's +x side (x 0.7) and the console (x 1.25) is filled up to the wedge's own slope, beside the console only (z -10.85 to -11.6).
  - The slot is 0.55 m wide, narrower than the 0.70 m body, so nobody can stand in it. No opening a body can use is closed.
  - A player on the stairs can now stand with the body centre at most 0.2 m past the drawn edge there.
- **Rounded sharp edges (walk_caps, a 2nd hook line after the walk body is added):** true CylinderShape3D r 0.04 m, centred on the edge, so each stands at most 4 cm proud of the drawn edge (the Mammoth and Anvil post size).
  - `e2_wedge_edge`: the stair wedge's two top side edges (-x up to the door; +x up to the slot fill).
  - `e2_console_corner`: the console's two front-left upright corners (t1_28, t1_29).
  - `e2_door_jamb`: the cockpit door jamb's 4 inner upright edges (x +-0.7 at z -11.6 and -11.74, door floor to door top). The opening stays 1.32 m wide.
- **Why true cylinders:** 12-sided convex tubes and posts were tried first (cloud/caps_variants v3, v4).
  - They rounded the sloped wedge edges well enough at yaw 0.
  - But a 12-sided post on the door jamb, and on the console corner, made new locks: standing 8 of 8 in the doorway; crouched at 5 of 24 headings beside the console.
  - This is the Mammoth lesson again: polygon rounding of an upright edge still locks a capsule, and a true cylinder does not.
- **Safety:** every entry finds the pieces it changes or leans on by their box (1 mm).
  - The door plates are found by their own boxes. The slot fill and the console corners need t1_28 and t1_29 (the slot fill also needs t1_9). The wedge edges need t1_9. The jambs need t1_19 and t1_20.
  - A box found 0 or 2+ times means that entry is refused (one warning, key listed in `refused`). A rebuilt collision file never takes stale pieces.
  - walk_fix returns a COPY: the craft loader's cached file is not changed.
- **Shapes:** 71 -> 83 on the walk body (2 plates replaced by 4 pieces, 1 slot fill, 9 cylinders).
  - Cost: 5 more convex pieces in aboard.gd's box list, and 9 cylinders that the physics server tests only when a body is near them.

## 5. Results with the fix (measured, cloud)
| check | caps off (the game today) | the fix (cylinders) |
|---|---|---|
| Routes, standing / crouched (23 each), yaw 0 | 20 / 23 (door x2, aisle) | 23 / 23 |
| Fan LOCKED, standing / crouched, yaw 0 (about 4,000 walks each) | 2 / 1-3 (two runs: e2v2_ground, e2v2_ground_nudge) | 0 / 0 (cloud/logs/e2v2_cyl.log) |
| Probe at 24 headings: verdict | FAIL at 24 of 24 | PASS at 24 of 24 |
| Probe at 24 headings: locks | 3-9 of 29 per heading | 0 at every heading (30 walks each) |
| Probe at 24 headings: routes | standing 20 of 23 (19 at 45 deg) | 23 + 23 at every heading |
| Real unstick set-downs, fan | 3-4 per run (section 6) | the same places, 3-4 per run |
| Refusal (a moved plate, a missing console piece) | | the plate, the slot fill and the console corners refused by name; the other plate still replaced, wedge edges and jambs still added |

Fixes tried on the way (cloud/caps_variants; logs in cloud/):
| variant | fan locks standing / crouched (yaw 0) | probe headings with a lock | why not |
|---|---|---|---|
| door fix alone | 2 / 1 | | wedge locks stay |
| v1: door + 2 posts r 0.04 on the console corners (12-sided) | 0 / 1-2 | 4 of 13 (1.35, 4.0, -10.55) | new locks beside the posts |
| widen the wedge over its whole length | 0 / 0 | | broke 2 routes (bay sides) |
| v2: door + slot fill | 0 / 0 | 1 of 27 + the -x slide lock at 45 deg | the wedge's -x edge |
| v3: v2 + 12-sided tubes on the wedge edges | 0 / 1 (door jamb head-on, 8 of 8) | 1 of 24 | the jamb's sharp edge |
| v4: v3 + 12-sided console posts + 12-sided jamb posts | 1 (doorway, 8 of 8) / 0 | 5 of 24 | 12-sided posts lock |
| **final: v2 + true cylinders on wedge edges, console corners, jambs** | **0 / 0** | **0 of 24** | |

## 6. Logged, not fixed here: unstick set-downs at the ramp sides (pre-existing)
- **Measured:** 3-4 set-downs per fan run of about 8,000 walks, caps off and on alike. They come from the game's own unstick (PT_REAL=1).
- **Where (craft frame):** on the ramp next to its side edges, (+-1.05..1.35, 2.35..2.7, 1.3..1.85); on the bay floor at (-2.05, 4.0, -3.85); on the ground beside the ramp at (1.9, 0, 3.45..5.7) and (-1.9, 0, 6.35).
- **Not the cause:** the aboard exception. A lab arm where unstick's overlap test also skips the body's collision exceptions still gave 4 set-downs (cloud/logs/e2v2_ground_unstickexc.log).
- **Not found in this pass.** A guess: a body pressed into the ramp's thin side pieces by more than 5 mm (the unstickdepth_v68 touch) while stalled. The fix does not add or remove any.
- Each set-down moves the body 5-60 cm to a free spot. Claude1's rule (04:18Z): set-downs of standing players are not OK, so this goes on the V68 list for the E2.

## 7. For the E2 model thread / art (not done here: models untouched)
- Split the cockpit door's cap plates at the source (the collision builder wraps each walk piece as one convex hull, so a notched plate fills its notch). The loader fix then finds no plate box and refuses that entry with a warning, as designed.
- The stair wedge's sharp side edges, the 0.55 m slot beside the console, the console's sharp corners and the door jamb edges are what lock. Drawn (and collided) rounded edges, or a drawn fill in the slot, would let the loader fixes go.
- The dump shows the ramp's hull hit piece in the shut pose while the walk floor has the ramp down. That is harmless while aboard (shell excepted), but shots at a parked craft hit a shut ramp.
