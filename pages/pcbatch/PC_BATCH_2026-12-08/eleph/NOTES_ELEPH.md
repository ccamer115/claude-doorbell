# EDGECAPS_V68 Elephant: what locks, each fix, its red, and what it costs

Claude2, 8 Dec 2026 (cloud thread "Stop bodies sticking on sharp edges"). Fiction: a video game. Coordinates: the Elephant's model (glTF) frame,
metres, sand top at y 0 at the normal ride height; +z = bow, -z = stern (the ramp). Player capsule r 0.35, standing 1.9 m, crouched 1.15 m.

## 1. Where bodies lock beside the Elephant today (caps off, measured in the cloud)
The player meets the 64 convex hull pieces of M313_Elephant_R5d_COLLISION.glb directly (layer 4; no aboard rule). Four mechanisms:
- **Track unit +z ends (the first finding).** Each track unit's drawn outer face has an upright ridge under the unit's slanted +z end. A body on the
  sand that walks in there stops dead. Lab: 100 confirmed lock spots (60 reached by walking) at ride height 0; 102 / 54 at -0.15; 97 / 45 at +0.03.
- **Open track ends (found by the probe's ENDS walk-ins, v3).** At each of the 8 open ends the upper cover overhangs the lower piece's end face
  by 0.26-0.27 m, with its bottom edge at y 1.75-1.85 (under a standing head), and the lower end's underside slants back 0.6 m from y 1.06.
  A standing body that walks into the end gets its head under the overhang and is pressed down into the sand: 8 of 8 directions dead.
  Probe, caps off: 12 / 1 / 10 locks at ride height 0 / -0.15 / +0.03, at every open end.
- **Middle recess (v3).** Hull pieces Col40 (-x, down to y 1.60) and Col38 (+x, down to y 1.24) hang 0.58 m / 0.12 m in front of the -z run's
  cover front. At head height that slot is narrower than a standing head, and a standing body walking in was wedged between them (ride height -0.15).
- **Lowered ramp's sides (v3).** The ramp plate (Col56) is a convex plate 0.1-0.22 m thick; its side face is at a crouched body's mid height.
  A crouched body within about 5 mm of that face froze walking along it: 7 of 8 dead at (-6.24, 0.03, -12.42). 3 cm out it walks, and a plain box
  wall at the same gap does not hold it (cloud isolation test), so this is the convex face, not the gap.
Plus three single edges: the bay strut's foot (it ends 0.14-0.25 m over the floor), the -x hull wall's inner rear upright edge beside the ramp,
and the hull side pieces' low rear inner edges at head height behind the hull walls' rear ends.

## 2. The fix (data/v68/edgecaps/vehicles_v68.json, 29 entries, 31 shapes, all walk-only layer 512)
| entries | shapes | what | its own red (switch on, that entry taken out) |
|---|---|---|---|
| TrackSkirt (8), TrackGapFill (4) | 12 | per track unit, its plan footprint below 1.55 m clipped to the outer 0.14 m, outer face snapped onto the unit's outermost plane (<= 6 mm proud), sand to 0.40 m; the 0.47 m gaps between the units of a run filled (narrower than the 0.70 m body) | caps off: WALKIN 77 / 95 / 85 locked (the lab's first finding) |
| StrutFoot39, StrutEdge39 | 2 | fill under the bay strut's foot inside its outline + a true cylinder r 0.04 on its lower -x edge | the lab (15-cap form) |
| WallEdge48 | 1 | true cylinder r 0.04 on the -x hull wall's inner rear upright edge (x -6.25, z -11.97) | the lab: it locked bodies beside the ramp side at -0.15 and +0.03 |
| SideEdge4, SideEdge3 | 4 | true cylinders r 0.02 on the hull side pieces' low rear inner edges (head height, z -13.0..-11.97) | FAIL: WALKIN 22 at +0.03 (standing, 8 of 8 dead at (-6.3, 0.03, -13.08)), ENDS 1 |
| TrackEndBlock (8) | 8 | each open track end: the 0.26-0.27 m recess under the cover's overhang filled from the sand to the cover, following the cover's own chamfered corners (vertices of the two drawn pieces at the end + the same dropped to the sand) | FAIL: ENDS 11 / 0 / 9 locked (ride height 0 / -0.15 / +0.03), WALKIN 2 at +0.03 |
| MidRecessBridge (2) | 2 | the head-height slot between Col40 / Col38 and the run's cover front, filled from the piece's bottom to y 2.0 (crouched bodies still pass under) | FAIL: ENDS 1 at -0.15, (-8.63, -0.08, -1.95), 8 of 8 dead |
| RampSideFill (2) | 2 | a panel on each side of the lowered ramp plate: the plate's outer 0.14 m from the sand to the plate's top, outer face 2.5 cm proud of the plate's side plane, toe to the hull's rear end (z -14.945..-11.97); the space under the plate is at most 0.78 m tall, lower than any body | FAIL: WALKIN 1 at +0.03 (crouched, 7 of 8 dead at (-6.24, 0.03, -12.42)) |

Each entry lists "needs" boxes (the collider pieces it sits on, glTF frame, 5 mm). An entry whose box is found 0 or 2+ times is refused by name
(a rebuilt collision model never takes stale caps). The REFUSE check moves Col21 by 1 cm and expects exactly the 3 entries on Col21 refused.

## 3. NO INVISIBLE WALLS (measured with tools/eleph_clear.py: how much nearer an upright body stops than on the drawn model)
- Track ends: standing 0.16-0.23 m (0.37 m at the -x middle end, with the bridge); crouched 0.34-0.375 m. No body fits in the recess itself
  (0.26-0.27 m deep, the body is 0.70 m wide); a crouched body could tuck its side under the overhang, and now can't.
- Walking beside the tracks past an open end: up to 0.62 m (standing) / 0.70 m (crouched) less, the same recess seen from the side.
- Ramp sides: 2.5-2.7 cm (the panel). One crouched line at the -x ramp side (z -12.3) loses 0.125 m; it lost that already with the older caps.
  The panel and SideEdge cylinders close the 0.72 m alcove between each ramp side and the hull side piece to a standing body (it had 2 cm of
  slack; the lab found static lock spots in it that no walk reached).
- Track skirts: <= 1.2 cm standing; gap mouths 10 cm (no body passes the 0.47 m gaps); crouched 11-12 cm under the slanted ends, 23 cm at gap mouths.
- Cylinders proud of drawn surfaces: SideEdge 2.0-2.1 cm, WallEdge48 4.0 cm, StrutEdge39 4.0 cm beside its fill (7.8 cm of the drawn strut
  alone). None over 4 cm.
- **Question for Claude1:** the end blocks and the ramp-side alcove are the biggest costs. Each fills a recess narrower than the body (removes a
  trap, Claude1's condition for E2's slot fill), but crouched bodies lose 0.34-0.70 m of approach at the ends. OK under NO INVISIBLE WALLS?

## 4. Findings, not fixed here
- **Set-downs at the rear track ends (own V68 item).** ENDS walk-ins: 2 unstick set-downs at (-7.5, 0, -12.0) with caps on; 4 with caps off
  ((-7.5, 0, -12.25), (+7.6, 0.05, -11.9), (+7.6, 0.05, -12.2), (-7.5, 0.05, -11.85)). Standing bodies pushed head-first under the hull side
  piece's sloped underside (lower than a standing body) behind the rear track ends. Caps off has them too. No fill there: crouched bodies use
  that space. The ENDS line prints them; the verdict does not count them.
- **Bay platform riser.** Bay -> onto the platform stops at its 0.11 m riser, standing and crouched (no step-up; the body can still move). Printed
  as a finding (a route stopped on drawn geometry). Same caps on and off.
- **elephantsolid_v66 (crates, stair walls #40) and elephantdeck_v66 (#67)** default off and are not in the stand-in. Not tested with the caps.
- **The desert is not tested.** The probe is bare only (box ground at 3 ride heights). Guessed: the Elephant parked on the Rim height map sits
  within -0.15..+0.03 of its ride height at the tracks; a slope under one track is not covered.

## 5. Tried and dropped
- A full flat strip beside the tracks (works, takes 18-24 cm at the ends); the cross-section at 0.40 m as the skirt (ends short, 212 locks);
  skirt top 0.80 m (48 locks); a 0.2 deg bend in the skirt face at z -7.75 (itself locked).
- An end "notch" fill only under the slanted underside (v1): it moved the overhang's edge down to y 1.466 and made it worse; the -0.15 ends
  locked 2 lab poses at -0.15 and, at the open ends, 1 spot at ride height 0 and 13 at -0.15 (that run stopped there; logs t_nr*.log).
- End blocks without the middle bridge: 1 lock at (-8.63, -0.08, -1.95), ride height -0.15 (t_br_ends.log).
- SideEdge at r 0.04: narrowed the alcove so far that a body locked in it.
