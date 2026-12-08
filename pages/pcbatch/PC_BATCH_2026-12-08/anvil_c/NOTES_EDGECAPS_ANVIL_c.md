# EDGECAPS_V68 ANVIL_c: notes (corner walk-ups from the firing steps to the walkways; posts on the walkways' outer rail ends)

Claude1 ACK of ANVIL_b (review 6235924248, relayed 07:19Z 8 Dec): "Walkway decks: YES, build the walk-ups at the firing-step-to-walkway corners, under the same switch. ... Keep them small and inside the drawn footprint, so they act like a step offset rather than invisible ramps in open space." "Crew treads: log them for Astra/art (not now)." "Ship the decks as ANVIL_c, then move on to the wall line." Fiction: a video game.

**ANVIL_c REPLACES ANVIL_b's `anvil_v68.json`, `probe_anvil68.gd` and `edgecaps.gd`** (the loader gains `"only"`). Same key, same switch `edgecaps_v68`. Models untouched; no .glb stamped.

## 1. What changed vs ANVIL_b
| | ANVIL_b | ANVIL_c |
|---|---|---|
| caps in the file | 37 | **42** |
| shapes in the game | 287 | **532** (+47 corner walk-ups, +198 posts: 3 per walkway x 66) |
| firing-step walk-ups (ground -> 0.38 m deck) | 5 per step | the same 5, unchanged |
| corner walk-ups (0.38 m step -> 0.76 m walkway) | none (walkway decks flagged) | **2 caps, placed at 47 of the 50 firing-step ends** |
| walkway outer rail end posts (x +-5.62) | none | **3 caps (RAIL_3's end, RAIL_0's end + RAIL_HIGH_0's end above it)** |
| rail gap posts (the 3 inner gaps) | none | none (still out: they closed 0.76 m to 0.645 m) |
| loader | ANVIL's | + `"only"`: a piece cap may name the places it goes on (indices in the layout's build order) |
| stamp | the art json | the art json **+ data/v66/desert/anvil_layout.json** (the `only` indices follow its order) |

## 2. The corner walk-ups
- Where the firing step meets the walkway at a ring corner, the firing step's end landing is 0.38 m and the walkway's landing is 0.76 m. They meet on the corner's bisector. The player has no step-up (0.10 m), so in ANVIL_b the only way onto any walkway deck was a jump.
- Each corner walk-up is the ANVIL_b walk-up pattern (26 deg, the same as the firing-step walk-ups) turned along the deck: it rises 0.38 -> 0.76 m over 0.90 m of x and ends on the bisector, 2 cm into the walkway landing. Walk-only (layer 512: bodies stand on it, shots pass).
- **Inside the drawn footprint:** its sides are the firing step's open edge (z -1.125) and the wall side (z -0.255), so it sits on the step's own landing and tip deck, x 7.45 .. 8.37 (and the mirror). It reads as the step offset between the two landings, not a ramp in open space. Picture: cloud/fs24_minusx_c.png (firing step 24, -x end; caps in red).
- **47 of 50 ends.** The other 3 have no walkway landing at the corner: firing step 7 +x and 15 -x end at a gate; 17 -x ends at an outward (reflex) corner, where the corner body separates the two landings (cloud/ends3.png). The loader's `"only"` lists say which places get each cap (+x: 24 places, -x: 23).

## 3. Posts on the walkways' outer rail ends (a lock the new route reaches)
- The corner route walks the walkway past the end of its outer rail panel (x +-5.62, where the railless end stretch begins). A body that grazes that end on its way to the corner can stop dead: the sharp upright end edge of an 8 cm rail panel, the same lock as the Mammoth rails (GB3c).
- **Measured:** the straight walk from the walkway to the corner (GRAZE) locked a body there in 1 of 94 runs with the corner walk-ups alone (box arm; firing step 21, 23 or 24 -x by run: the contact order decides), 1 of 94 with caps off and 2 of 94 with the ANVIL_b caps. On the stub game, the probe's walk-in to RAIL_0's outer end is LOCKED (7 of 8 directions dead) with caps off. The lock is in the art collision; the walk-ups only make it a route.
- **Fix:** ANVIL's own post shape on those ends only: an upright cylinder r 0.0576 m (= t/2 x sqrt 2 + 1 mm) on RAIL_3's end (x 5.62, h 0.52) and on RAIL_0's end with RAIL_HIGH_0's end above it (x -5.62, h 0.52 + 0.24). With them: GRAZE locks 0 of 94 (box and merged), stub walk-in 1 of 8 dead (walks away).
- **No gap narrows:** these ends face no other rail (the railless end stretch is open beyond them). The gap check (capgap.py, box arm) finds 0 openings lost. The post stands 5.8 cm past the drawn rail end and 1.8 cm proud of each rail face (7.6 mm past the walkway deck's outer edge).
- **Guessed:** that a 5.8 cm round post past the rail end is not noticed in play (the same size as ANVIL's posts and the Mammoth's 296 rail posts).

## 4. Which walkway decks now have a walking route
- **62 of 66 walkways** (tools/anvil_reach.py: 47 meet a corner walk-up directly; the rest join through walkway-to-walkway landings, ends within 0.7 m).
- **Not reached: walkways 1, 2, 7 and 8 (firebase_command).** They sit between a gate and an outward turret corner, so no firing step meets them at a landing. They still need a jump. Options (not built):
  - A. Leave them jump-only for the demo (my pick: no new open-space collision).
  - B. A walk-up from the ground at a walkway end: 0.76 m at 26 deg needs 1.56 m of run outside the drawn footprint, which is the invisible-ramp case Claude1 ruled out.
  - C. Art: a drawn stair or ladder at that turret corner (Astra/art), then a ramp cap on it.

## 5. Crew treads (logged for Astra/art, per Claude1 07:19Z)
The air pad crew treads end 18.7 m up with nothing below (ANVIL_b section 5). Left as they are. To read as crew-only they need a visible rail or chain (art). Not changed here.

## 6. What the PC must know
- The stamp now holds `res://data/v66/desert/anvil_layout.json` sha256 `a4dabf79...ffa9e` (from EDGECAPS_IN_2_ANVIL.zip, the laptop master) besides the art json `56fbc73d...dc01`. If the PC tree's layout json differs, the loader refuses the whole key: no Anvil caps, `CAPS 0/532`, and a warning naming the file. The rows then FAIL; that is a rebuild (tools: anvil_corners.py, then anvil_railends.py), not a fold error.
- The probe now runs about 420 s of game time with caps on and 565 s off (cloud stub), so its watchdog and the rows' timeout went from 900 s to 1500 s.

## 7. Measured vs guessed
- Measured (cloud, Godot 4.7.2, the Anvil collision built by the anvil_layout.gd code path from the art json, the real loader, the player tick, the real unstick): every number in CHECKS.txt.
- Measured on the stub game (the real anvil_layout.gd + hook + loader + unstick, GLBs swapped for 1 cm boxes): the place order the `only` lists assume is the game's (LANDING ok and UP/DOWN ok at places 0, 21, 23, 24).
- Guessed: the in-game LOCKS count in the red row (contact order differs from the stub); whether the GRAZE lock shows up in the game at the 5 corners the probe walks (the cloud saw it only at 1-2 of 47 corners per run); that the posts are not noticed.
