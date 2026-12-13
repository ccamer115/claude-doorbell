# CRV17C RINGSHAPE: ringshape_v70, the 2 km ring's masses and necks (refill 16 step 2). DRAFT 1, DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~19:50Z. Fiction: a video game.

Costa (19:16Z): "I just want it in a radius, maybe 2 kilometers around the base ... Let's not worry about quadrants." This is the first full-ring draft of the masses and necks. It has one switch, ringshape_v70. The switch is **DEFAULT OFF** because it is a terrain switch, and PLAY_SAFE should carry `set "REACH_RINGSHAPE_V70=off"`. Kill date: Wed 16 Dec 20:00Z.

## Apply order (all apply clean on a fresh 79967f4c = 8d973774 + main 895bbfae + I5 v3; checked with git apply --check, then apply, in this order)
1. `CRV17C/M7/M7_rockvary_v70_on_v3_895bbfae.diff`
2. `CRV17C/M7/M7_ADD1_fitgauge_on_M7.diff`
3. `CRV17C/T1/F5/T1_F5_ringtor_v70_MONDAY_on_v3.diff`. Only the loader line sits next to ringtor's.
4. `RINGSHAPE_ringshape_v70_on_v3_M7_F5.diff` (this job; 7 files, +1,865/-6). Overlay copies are in `files/`.

There are no binaries and no new art. Every piece is one of the 6 existing Astra DFB-01 R1 cliff or outcrop meshes.

## What it does
- **The pieces.** `data/v70/ringshape/pieces.json` holds 1,650 pieces. Each carries its own size, height, tilt (up to 8°) and turn (`rv`), so no two are a copy-paste. The RS-2 gauge checks this: 1,650 distinct looks and 0 twins.
- **How they load.** They join the props list through `sim/v66/desert/loader.gd json("props.json")`, the same hook ringtor uses. The picture, the near rock bodies, rockfit and the walk grids therefore all see them.
- **Sitting on the ground.** Each piece is placed live on the ground: the lowest ground under its footprint, minus 15 % bedding, minus the tilt sink.
- **Collision follows the drawn rock.** `fps/v70/rockvary/rockvary.gd` (M7) now takes a row's own `rv` when it has one, whether M7 is on or off and whatever the rock's size. The drawn transform, the body tilt and the box/rockfit scale all come from that one `rv`. A box built from the drawn `dim` is not scaled again. The 3 `RockVaryV70.on()` checks in desert_game_node also let `rv` rows through. With the switch OFF there are no `rv` rows, so every path is byte-for-byte as before.
- **Generator.** `gauge/gen.py` (seed 170) builds the pieces. Pass it `data/v70/ringtor/tors.json` so the pieces keep 45 m clear of every tor.

**Layout** (picture: `ringshape_draft1.png`; bearings 0 = east, 90 = south):

| Part | What it is |
|---|---|
| Inner broken ring (~1 km) | Cliff and outcrop chords with 6-8 m foot gaps every ~50 m (infantry permeable, not vehicle gates). Vehicle gates 44-78 m wide at 94°, 149°, 205°, 308° (the T1 post) and 351°. |
| A, north | A low shelf (keel pieces 2.6-3.4 m, below the 4 m standing-layer line) about 600 m long, with 3 vehicle gaps of 60-68 m and foot notches every ~40 m. A stays open vehicle ground (second level 0.103, limit 0.15). |
| Outer broken ring (~1.4 km) | Gates at 15° (inside T5's new zone, left open), 64°, 124°, 179° and 322°, each staggered ~30° from an inner gate. |
| 6 radial spurs | Join the two rings into compartments with one outer gate and one inner gate each. Tanks have to drive round (long-safe paths in 4 quadrants). |
| D, south | A central mass 3 rows deep (~80 m) with a second tier, on the butte foot, cut by foot gaps. |
| C, south-east | Canyon walls flanking a ~60 m channel from the plateau foot in past the Kilo-road Pelican. |
| E, west | A designed mass ~1.1 km west (splits E3's pair) and 6 callout pedestals at the pocket E spots. |
| Sight wall | One unbroken 550 m wall between A and E (MAPSTUDY3 pattern 6). |
| Outcrop fields | Standable fields in B, C, D and E, none in A. |
| Sight fins | Narrow keel fins, under 6 m wide, so they don't count as a standing layer. |

Everything stays 120 m clear of the 16 ring-edge entry points the waves use.

**Changed by the 19:38Z ruling:**
- Pocket B's gate posts are tors T1 and T3, so this draft has no B posts and no B belts.
- The B belts get fitted to the R1 full-ring routes when those land.
- No pieces go in T5's new zone (bearing 12-28°, 1,150-1,550 m).

## Gauges
**Ring gauges** (P2 `ring.py` + `ring2.py` + `q1_check.py`, real Rim v4 heights 57fd7601). Logs: `logs/q1_on_draft1.txt`; red = today, `logs/q1_red_today.txt`.

| Row | Today (red) | Draft 1 |
|---|---|---|
| RW second level within 30 m (0.20-0.30) | 0.060 FAIL | **0.278 PASS** |
| RW pocket sectors >= 0.40 (need 2) | 0 | **2 PASS** (C 0.484, D 0.448; B 0.214, E 0.279) |
| RW sector A <= 0.15 | | **0.103 PASS** |
| RW/F1 tank-passable 1,000 m arc <= 0.60 | 0.994 | **0.116 PASS** |
| F1 1,400 m arc <= 0.70 | | **0.253 PASS** |
| F1 gates >= 28 m on the 1,000 m arc (6-12) | | **8 PASS** |
| F1 long-safe quadrants >= 3 | | **4 PASS** |
| RW sightline rays past 400 m <= 0.12 | 0.236 | **0.116 PASS** (F6 3/3 too) |
| RW/F1 distinct tank paths <= 8 | 15 | **10 FAIL** |
| F1 least-cost path p10 width >= 28 | 16.0 | **16.0 FAIL** (same as today) |
| every bearing reaches Anvil | 16/16 | **16/16** |

So RW is 5/6 and F1 is 4/6. F5 shows 0/2 here only because these runs were made without RING_TORS; the tors are their own switch.

**Why the p10 row fails, and a better narrows number:**
- The least-cost path hugs corners and threads today's boulder scatter. Today scores the same 16 m.
- A second check, `gauge/narrows.py`, finds the widest route each bearing can take from the ring edge to Anvil's pad (maximin width). Draft 1 is >= 40 m on 15 of 16 bearings.
- At 45° it is 24 m, exactly as today. That is terrain at the plateau-foot entry, not ringshape. Log: `logs/narrows_widest_route.txt`.
- I suggest Y1 ring_gates.py uses the widest-route width for the no-gate-under-28 m rule.

**Why the path count fails:**
- The 3 open A bearings and the 225° bearing each stay their own path.
- The merge rule (more than 50 % of cells shared beyond 600 m) flips with small moves.
- Next step: fit the compartments to the R1 routes.

**Godot gauge** `tests/v70ringshape/ringshape_gauge.gd` (headless, Godot 4.7.2, live Rim heights):

| Row | ON (env on) | RED env off / data default | RED nofit (rows lose `rv`) |
|---|---|---|---|
| RS-1 pieces in props list | 1,650 = data, other rows unchanged (33,478; +32 with ringtor on) | **FAIL** 0 | PASS |
| RS-2 no copy-paste | 1,650 looks, 0 twins | **FAIL** | PASS |
| RS-3 nothing floats | 0 | PASS | PASS |
| RS-4 collision = drawn (every piece) | 0 of 1,650 mismatched | **FAIL** (0 pieces) | **FAIL 1,650 of 1,650** (worst 5.98) |

- Exit codes: 0, 1, 1, 1. Logs are in `logs/`.
- The M7 gauge (`rockvary_gauge.gd`) still passes 0 fails with ringshape off and on.
- `--check-only` on the 5 changed scripts gave no parse errors.

## Costs (measured where the cloud can, guessed where marked)
- **Draws:** +9 rockcell mesh-cells (MultiMesh, 2048 m cells) over 244 today. Because the meshes are the same, that is at most about +9 draws, fewer in view.
- **Near bodies:** the most rock bodies within 300 m of one spot goes from 278 to 303 (+9 %).
- **Triangles:** NOT measured. The cloud has no rock .glb files. The 1,650 instances are 440 stair, 406 keel, 235 saddle, 193 brow, 191 ramp and 185 flute. This needs a quiet-PC frame row with a control arm (the job's own last gate).
- **Nav:** a rebake is required before ON. The pieces change the walk grids.

## Not done / open
1. **The rings read as circles from the air.** The fixed-radius arc gauges (1,000 and 1,400 m) pulled draft 1 into two concentric broken rings. They are broken and varied up close, but too regular for a natural map. Draft 2 should bend them into ridges with varying radius once ring_gates.py (Y1) measures real crossings instead of one circle.
2. The B belts and the E pinches still need fitting to the R1 full-ring routes when they land in CRV17C/R1/. The E pinches are the inner gates at 149° and 205° (44-66 m) for now.
3. Shallow-wash height stamps (B, C, E) are not done.
4. Still owed before ON: nav rebake, quiet-PC frame row with a control arm, every wave type reaching Anvil in game (gauge level only: 16/16 bearings), and Y1 ring_gates.py.
