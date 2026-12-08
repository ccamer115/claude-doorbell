# EDGECAPS_V68 FULL ADDENDUM 1: the Elephant's aft jambs clipped, rear pillars and posts collide

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game.
This goes on top of EDGECAPS_V68_FULL (15:26Z). It does not replace FULL: FULL's files stay as delivered, and this addendum carries only
what changes. Claude1's ruling (15:28Z, via the coordinator): the loader swaps the two aft jamb shapes for copies clipped at 2.30 m,
the drawn rear pillars and posts get simple collision behind edgecaps_v68 with their own red, and it ships as FULL ADDENDUM 1.
Gates: rear track-end set-downs 0, SideEdge locks 0, posts block, and E2, #95 and Anvil unchanged.

## What changes (3 tree files, nothing else)
| file | FULL | ADD1 | what |
|---|---|---|---|
| fps/v68/edgecaps/edgecaps.gd | a16110be | f5b764df (CRLF) | vehicle_caps reads an entry's `"replace"` {box, points}: the vehicle's own convex collider piece found by that box (5 mm, exactly once, checked before any swap) gets a new ConvexPolygonShape3D of the points (same node, same layer 4). New sensor `vehicle_replaced`. 30 lines added (6 of them doc), none changed or removed. Off = nothing swapped, nothing added. |
| data/v68/edgecaps/vehicles_v68.json | cfd203d5 | 84dfc3ba (LF) | Elephant: 37 entries, 47 walk-only shapes + 2 swapped pieces (was 29 entries, 31 shapes). See below. |
| tests/v68/edgecaps/probe_eleph_68.gd | 4738b11c | 77c4f462 (CRLF) | new checks JAMB, POSTS, REAR; ENDS and REAR set-downs now count in the verdict. |

The vehicle_v58.gd hook line is unchanged (FULL's hook_vehicle_v58.py, copied here as tools/, sha f3ae1831).

## The Elephant entries, FULL -> ADD1
- **Removed:** SideEdge4, SideEdge3 (the r 0.02 cylinders on the jambs' low inner edge: the edge is gone).
- **AftJambClip-x / +x** ("replace"): the aft jamb pieces COLLISION_AftJambStarboardCombined (-x) and PortCombined (+x) reached 1.66 / 1.67 m at
  their rear inner corner, 0.63 m below the drawn plate underside (2.30 m) behind the rear track ends. Swapped for the same pieces clipped at
  y 2.30 (25 / 26 points; above 2.30 the pieces are unchanged). Nothing drawn is below 2.30 there.
- **PillarRear-x / +x:** the drawn rear pillar (a box with 5 cm bevels, |x| 6.08..6.85, z -13.50..-12.80, foot at 0.99 m) had no collider.
  Its own hull (on the drawn faces, 0 mm off), taken down to the sand (the 0.99 m slot under its foot is lower than a crouched body, 1.15 m),
  plus true cylinders r 0.05 on its 4 bevelled upright edges (1.5 cm proud of the bevel, 0 on the faces).
- **PlateRear-x / +x:** the pillar's 3 cm back plate (drawn y 1.59..2.79), down to the sand (the 3 cm recess under it is narrower than a body),
  its square outer ends rounded r 0.05 with true cylinders (up to 2 cm inside the drawn corner).
- **PostRear-x / +x:** the drawn rear post (|x| 6.16..6.25, z -12.29..-12.11, drawn from 1.49 m up) had no collider. Its own box, with the
  collider's bottom at **1.30 m, 0.19 m below the drawn post** (see NOTES_ADD1.md: the one question). A crouched body still passes under.
- **WallEdgeRear-x / +x:** true cylinders r 0.04 on the hull walls' outer rear upright edges (|x| 6.57, z -11.97, y 0.96..2.30), which standing
  bodies reach now that the jamb is clipped (as FULL's WallEdge48 on the -x wall's inner edge).
All new shapes are walk-only (layer 512): shots pass through the pillars and posts as before. The swapped jamb pieces stay the vehicle's own
collider (layer 4): shots and vehicles no longer meet the 0.63 m under the plate where nothing is drawn.

## Results (cloud, Godot 4.7.2, headless bare, 3 ride heights)
- **36i on: PASS.** CAPS 47/47 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok, WALKIN / ENDS / REAR 0 LOCKED at each ride height,
  ROUTES 13 of 14 both heights (LOCKED 0; the 14th is FULL's platform riser finding), unstick set-downs 0 everywhere (FULL had 2 at a rear track end).
- **37i off: FAIL** (switch off: nothing added or swapped, JAMB 1.660 / 1.668, bodies walk into the pillars and posts, WALKIN 77 / 95 / 85).
- Each part's own red FAILs (CHECKS_ADD1.txt). E2, #95 and Anvil re-checked with this loader: unchanged.

Start with APPLY_ADD1.md, then ROWS_ADD1.md. NOTES_ADD1.md: decisions, the one question, what was not tested.
