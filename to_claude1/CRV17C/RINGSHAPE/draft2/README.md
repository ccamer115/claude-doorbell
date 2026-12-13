# CRV17C RINGSHAPE DRAFT 2: five pockets placed from the R1 v2 routes, no rings. ringshape_v70, DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~20:05Z. Fiction: a video game.

Draft 2 follows the terrain review of draft 1 (19:47Z, "pockets, not rings") and the R1 v2 rulings (19:53Z). It is built on R1 v2 (`CRV17C/R1/routes.json`) and will be refit when R1 v3 lands, since v3 merges lanes to about 24 routes.

## Apply order
These apply clean on a fresh 79967f4c (checked):
1. M7 diff
2. M7 ADD1
3. T1/F5 ringtor
4. `RINGSHAPE_DRAFT2_ringshape_v70_on_v3_M7_F5.diff` (sha bb7c9a26; it replaces the draft 1 diff, and the code is the same apart from the data and one gauge fix)

Overlay copies are in `files/`. The switch, reader and M7 `rv` path are as in draft 1 (see `../README.md`).

## What draft 2 builds (generator `gauge/gen3.py`, seed 1703, reads routes.json)
**Both rings are deleted.** Every ridge is a bent polyline: no straight run over ~45 m and no constant radius. Ridge control points are nudged onto the local rise, and fins run on the NW-SE wind grain.

**One mass per R1 route pair** (the 10 `split_masses`), each in its pocket's own character:

| Pocket | What gets built |
|---|---|
| A, Salt Pan | Only a low broken shelf of keel pieces (2.6-3.4 m, below the 4 m standing-layer line), bending, with foot notches. Second level stays 0.08. |
| B | A bent cliff spine plus a dense rock fill, so tanks go round and infantry go through. |
| C | Two ridges converging in a V that opens toward Anvil, with rubble in the mouth. |
| D | Three irregular fins on the wind grain with foot cuts, plus a rock maze 13 m apart (Geonosis). |
| E (loosest) | 3 raised posts and loose rubble per mass. The hull art is owed, so rock stand-ins are used. |

**Other pieces:**
- **Pinches.** Every vehicle route's pinch is built as staggered posts on the bend: one side 30-55 m earlier along the lane, the other side later. Pinches are 44-56 m wide, each with its own look (5 rock families in rotation). The D1/D2 Butte Gate is 60 m.
- **Callouts.** 104 of the 129 proposed callouts get their piece:
  - tor: a 2-tier stack
  - pedestal: a saddle with a standing keel; in A, a single narrow keel
  - hull piece: a flat tilted ramp stand-in
  - The other 25 fall inside a lane, pad or tor keep-out, so they were skipped. They need a nudge in R1 v3.
- **Pocket texture.** Standable outcrops round each pocket's masses, with open ground kept between the pockets.
- **Sight fins.** 370 narrow fins (one side under 6 m, so not a standing layer) spread outside the Salt Pan.
- **NW sight wall.** Broken into 4 staggered fins.

**Lanes kept open.** Nothing comes within 36 m of a vehicle lane's centre line (lane drawn 60 m wide, plus 6 m) or within 6 m of a foot path, except the pinch posts. Nothing goes inside a pad keep-out, and pieces stay 25 m or more off every tor at its R1 v2 spot.

## Gauges (logs/)
| Check | Draft 2 | Note |
|---|---|---|
| RW second level 0.20-0.30 | **0.277 PASS** | |
| RW 2 pocket sectors >= 0.40 | **PASS** (C, D) | |
| RW sector A <= 0.15 | **0.080 PASS** | |
| R1 vehicle lanes (23): narrowest clear width from ringshape pieces | **37.0 m**, none under 28 m | `r1_lanes_clear_draft2.txt` |
| Widest-route narrows, 16 bearings | min 24 m at 45°, same as today (terrain) | `narrows_widest_route.txt` |
| Open ground (no piece within ~30 m) | 0.685 | Target about 0.70 |
| Godot RS-1..4 ON | **PASS** (2,504 pieces, 0 twins, 0 floating, collision = drawn 0 mismatched) | Reds FAIL: env off, data default, and nofit (all 2,504 mismatched). M7 gauge still passes. |
| q1 F1/RW 1,000 m arc passable <= 0.60 | 0.931 FAIL | See conflict 1 |
| q1 F1 1,400 m arc <= 0.70 | 0.94 FAIL | Conflict 1 |
| q1 arc gates 6-12 | 30 FAIL | Conflict 1 |
| q1 distinct least-cost paths from 16 compass points <= 8 | 15 FAIL | Conflict 2 |
| q1 long-safe quadrants >= 3 | 1 FAIL | Conflict 2 |
| q1 least-cost p10 width | 16 FAIL | Same as today (boulder scatter); see draft 1 README |
| sightline rays past 400 m <= 0.12 | 0.149 FAIL (today 0.236) | The 60 m clear lanes and the open Salt Pan keep long views; more fins would eat the open ground |
| path rule: compass paths bent round a mass | 10 of 15 | Conflict 2 |
| path rule: arrivals >= 300 m apart | 0 m | Conflict 2 |

**Gate conflicts the terrain owner needs to rule on:**
1. **The arc rows ask for a ring.** A circle at 1,000 m (or 1,400 m) can only be 40 % blocked if something runs along that circle. Draft 1 passed them by being a ring; draft 2 has open ground between pockets and fails them by design. I propose that Y1 ring_gates.py (R1 routes plus wave reachability) replaces the arc rows for ringshape.
2. **The q1 path rows use 16 compass points across open ground.** About 70 % open ground lets a least-cost tank path run nearly straight between pockets. The designed R1 routes are what bend: every pair splits round its mass, and their Anvil arrivals are 302-306 m apart (R1 README). I propose the path rules are checked on the R1 routes (are they still open and still the cheapest?) rather than on compass spokes, or that the open-ground target drops.

## Costs (per switch; draft 2 alone)
- **Draws:** +9 rockcell mesh-cells (2048 m cells, MultiMesh) over 244 today. Same meshes, so at most about +9 draws.
- **Instances:** 2,504 (982 stair, 630 keel, 556 saddle, 138 brow, 101 flute, 97 ramp).
- **Collision bodies:** the most rock bodies within 300 m of one spot goes from 278 today to **675**, at (0, 1,200), the D pocket. **This is a perf risk**: bodies are re-chosen every 2 s within 300 m. Thinning D's maze and texture is the first lever if the PC frame row objects.
- **Triangles:** not measurable in the cloud (no rock .glb files). The PC frame row with a control arm is owed.
- **Nav:** a rebake is required before ON (AA1 nav_check when it lands).

## Open
- Refit on R1 v3 (merged lanes; C2 moved east, at least 300 m from D) when it lands.
- Re-place the 25 skipped callouts.
- E hull pieces need art (rock stand-ins now).
- The shallow-wash and 3-4 m ravine height stamps (Geonosis) are not done. They need the height-stamp ruling path under this switch.
