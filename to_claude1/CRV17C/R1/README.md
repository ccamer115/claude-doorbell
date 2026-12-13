# R1 routes v3.2, WHOLE 2 km ring. Claude2 cloud, 13 Dec ~21:35Z. Fiction: a video game.
v3.1 is kept in `v31/`, v2 in `v2/`. Everything in v3.1 still holds; only the heavy gates moved.

## v3.2 (21:16Z ruling: heavy lanes re-routed onto the Beetle's line, no ground patch). Measured.
- **The heavy lane is the Beetle's own least-cost line on the scarab grid** (the tree's `bake_nav.class_grid`, the grid `nav_scarab.bin` is baked from; today's props + T5 at its X1 spot). `scripts/beetle.py` -> `beetle_lines.json`.
  - Pocket B: compass 45 deg, 1,902 m (ratio 1.12 vs 1,700 m straight; AA1's base walker reads 1.05 on the same bearing).
  - Pocket E: compass 247.5 deg, 1,890 m (1.11; AA1 base 1.03).
  - Both pockets have a walkable Beetle line today, so both get a gate.
- **Kilo Heavy Gate** at (710.9, -462.4), 848 m from Anvil, 153.3 m open today. Posts (728.0, -530.1) and (683.1, -389.9).
- **Hamlet Heavy Gate** at (-802.6, 282.6), 851 m, 192.4 m open today. Posts (-794.1, 358.9) and (-807.7, 202.8).
- Each gate is built 78 m wide: two buttresses staggered 100 m, 58-60 m off the Beetle line, and at least 139 m clear of every lane and foot strip.
- **B1 safer and E3 safer stay vehicle lanes,** each with its own 40-60 m pinch again (Kilo Neck safer line, Hamlet Gap safer line).
- **Beetle floor** (`beetle_floor.txt`, scarab grid, 16 compass bearings, ring edge -> pad band, AA1 endpoints): **12/16 from 4 sides, with and without all 72 R1 posts** (heavy gate posts, pinch posts, B gate tors). This equals AA1's base (90-157.5 deg refused today). Pocket A bearings 315, 337.5, 0 and 22.5 all reach.
- **Y1 RINGGATES ALL RESULT PASS** (`y1_v3/`): CAND 6/6, REDW and REDG fail as they should.
- json: `heavy_gates` (with `on`, the Beetle line it sits on) and `heavy_lanes_beetle` (the two line polylines). The picture draws the Beetle lines as black dashes.
- For ringshape and F4: nothing else (masses, cover, callouts) inside a 78 m gate, or within 40 m of a Beetle line.

## v3.1 (20:39Z + 20:44Z fixes), measured. Y1 RINGGATES ALL RESULT PASS again (CAND 6/6, REDW and REDG fail as they should)
- **Every pair arrives at least 300 m apart** on ringshape's measure (the distance between the lanes' points nearest Anvil): A1 306, A2 380, B1 303, B2 304, C1 302, C2 303, D1 302, E4 305, E3 303. Merges now stop 550 m from Anvil, so each lane keeps its own arrival.
- **T5 is at least 80 m from every lane edge:** A2 risky 81, B1 risky 81, A2 safer 88, B1 safer 86 m (T5 radius 18 m, lane half 30 m). The lanes moved; T5 did not.
- **A2 safer is 1.54x straight** (was 2.05x). I re-routed that one lane alone (`scripts/a2_only.py`, keep-off-the-twin cost 1.5 instead of 4).
- **Heavy gates:** each post now sits 53-60 m from the heavy lane's centre, so the 78 m lane stays clear. Each post also sits at least 14 m clear of every other lane strip (30 m half) and foot strip (10 m half). Kilo Heavy Gate posts (466.8, -898.6) and (651.3, -892.3); Hamlet Heavy Gate posts (-956.4, -437.8) and (-809.9, -477.7).
- **B1 safer and E3 safer have no 50 m pinch any more.** Their only pinch is the heavy gate, 78 m wide.
- **Count: 34 routes (22 vehicle, 12 foot).** That is up 2 from v3 because the E2 link and C2 safer no longer merge near Anvil. Open ground is 78.8% of the ring.

(The v3 notes below still hold, except the "Still open" list: its items 1-3 are fixed above.)

v2 is kept in `v2/`. Files: `routes.json`, `R1_ring_routes.png` (routes, pinch names and posts, heavy gates, split masses, callouts, Beetle keep-out), `y1_v3/` (gate run), `scripts/`.
Run order: `realw.py <tree> <height_2m.r16> realw/clr2.npz`, then `ring_v2.py`, `final.py`, `draw_v2.py`. About 9 min in the cloud.

## Gate result: Y1 RINGGATES ALL RESULT PASS (measured, `y1_v3/run_ring_gates.out`)
| row | result |
|---|---|
| CAND | 6/6 gates pass: tanks, light vehicles and hover 20/20 lanes reach Anvil with a gate of at least 28 m; foot 12/12 |
| REDW (closed wall at r 1,000) | fails as it should |
| REDG (20 m gap at r 600) | fails as it should |
nav_check was not run; Y1 uses the tree's own bake_nav.py grids.

## What changed from v2 (19:53Z review, refill 17, Y1 note, 20:04Z and 20:15Z notes)
- **Widths come from the game's real 2 m nav grids** (Y1's method: a sampler-triangle slope over the class limit, or a nav prop + 0.5 m, is closed; the wraith grid for every lane, soldier for foot). The 40 deg butte step and the 24-26 m C and D spots are now seen. D1 and D2 pass.
- **Merged:** where two lanes run within 100 m of each other for more than 200 m, the later one takes the earlier one's line (one trunk). The E2 lane and foot are now served by A1, C2 safer by C1 and C2's trunk, D2 safer by D1. **32 routes (20 vehicle, 12 foot) instead of 36. Open ground is 79.6% of the ring** (outside 60 m lane strips and 20 m foot strips). I stopped at 32, not ~24. The remaining lanes are separate approaches; cutting further would leave an approach without its safer twin.
- **Butte Gate** (-45, 1,089), 60 m, on D2 and D1 safer; D1 risky now goes east of the butte. **C2 arrives from the SE** at game angle 30 deg (its trunk is shared with C1 from 950 m in).
- **C1 entry moved to game angle 22 deg.** On the real grid, the SE edge from 26 to 59 deg is canyon or plateau, with no 28 m start within 42 m.
- **B1 stays outside the Salt Pan outer band** (305 m from its centre); only the A3 link enters it.
- **T5 at its X1 spot** (528, -1133) is solid for every route.
- **Heavy gates** (75-80 m, two staggered buttresses 100 m apart): **Kilo Heavy Gate** on B1 safer (82 m open today) and **Hamlet Heavy Gate** on E3 safer (104 m open today). No cover or callouts may go inside them.
- **Pinches** are now staggered posts on a bend, each with its own look (json `pinch.posts`, `pinch.look`). Pocket A posts are 80 m apart, to keep A open and Beetle-passable. B neck = T1 + T3.
- **Proposed B/C pinch names:** Kilo Neck (B1), East Knoll Gap (B2), Canyon Mouth (C1, shared trunk with C2), Stair Rocks Gap (C2 approach). Accepted names kept: Wells Gate, Wreck Neck (now on A1), Hamlet Gap, Butte Gate.
- **Titan Beetle keep-out:** no callout or post inside r 525 m between game angles 355 and 95 deg. 3 pieces were moved out to r 540.
- **Pocket A callouts** are low shelf pieces, up to ~290 m apart.
- **Arrival gap** now uses ringshape's measure (the distance between the two lanes' points nearest Anvil). v2 by that measure was 166 m on B2 and 275 m on C2, not 302-306 m.
- **Short links** (A3, E1) are exempt from 1.15x; both have a bend (json `checks.bend`).

## Still open (measured, my own stricter on-line checks; Y1 passes)
1. **Arrival gap under 300 m on 3 pairs:** A1 252 m, B1 258 m, E3 176 m. The merge snapped their inner ends onto neighbouring trunks. B2 304, C1 350, D1 302, E4 305, A2 322.
2. **T5 is 53 m from the A2 risky lane edge and 63 m from B1's** (rule: at least 80 m). Smoothing and merging pulled the lines in from the 125 m keep-out.
3. **A2 safer is 2.05x straight** (cap 2x).
4. **D1 foot is 1.04x the length of its lane** (should be shorter).
5. The on-line minimum width (4 m pooled, the drawn line only) reads under 28 m in places on several lanes. Y1's lane-tube gate (the official one) passes on all 20, so builders must keep the whole 60 m strip open, not just the line.
