# CRV17C RINGSHAPE DRAFT 3: ringshape_v70 refit on R1 v3.1, with the AA1 rulings. DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~21:20Z. Fiction: a video game.

`RINGSHAPE_DRAFT3_ringshape_v70_on_v3_M7_F5.diff` (sha 29d53776) replaces draft 2c and the interim v3 build. The apply order is the same: M7, M7 ADD1, T1/F5, then this diff. The code is unchanged; only the data and the generator changed. It has 2,044 pieces, all existing DFB-01 R1 rock meshes, each with its own size, tilt and turn. Collision matches the drawn shape (M7 rule). Switch `ringshape_v70` is OFF in `data/v70/ringshape.json`; env `REACH_RINGSHAPE_V70=on|off` wins, and PLAY_SAFE has `set "REACH_RINGSHAPE_V70=off"`. Kill date: Wed 16 Dec 20:00Z.
Picture: `ringshape_draft3.png`. It shows the R1 v3.1 lanes, the heavy gates, the pinch names, the Beetle-size walker paths (red dashed; x marks a refused bearing) and the tank paths.

## What changed from 2c
- **Placed from R1 v3.1** (CRV17C/R1/routes.json, 20:59Z): 22 vehicle and 12 foot routes, 9 split masses, 140 callouts.
- **Pinches are R1's named posts.** Two staggered posts per pinch sit on R1's spots, each built in the pinch's own look (the look text maps to existing meshes). A post is nudged at most 45 m along or out from its spot, but only to clear foot paths and the 60 m strips of other lanes. In pocket A a post is a single low piece. B1 Kilo Neck uses tors T1 and T3, so no posts are built there.
- **Heavy gates (AA1 point 1):** Kilo Heavy Gate (B1-safer) and Hamlet Heavy Gate (E3-safer) are built from R1 v3.1's posts, with 3 pieces per post, pulled in to the 78 m gate. Hamlet is 78.9 m. Kilo is 87 m, because its east post (R1: 19.5 m from another lane strip) can't come in further. The whole heavy lane is kept 78 m + 6 m clear. In v3.1 these heavy gates are the only pinches on those two lanes.
- **Pocket A stays Beetle-passable:** separate pieces in A are at least 80 m apart, edge to edge. The foot cuts inside the low shelf are under 8 m and read as solid to any vehicle.
- **Rule 20:29Z:** rock scale is 1.0 or less within 40 m of any vehicle lane and inside the heavy gates. Nothing is placed within 90 m of the 16 ring-edge entries (r 2,000 m). Nothing touches the 16 straight Titan Beetle lines (r 475 to 160 m, 48 m + 6 m). The Beetle keep-out from 2c is kept.
- **Tank lane through C:** on draft 2c, the AA1 tank and Locust from 135 deg took a 2.7x detour. Draft 3 keeps their base path clear (`gauge/xlanes_d3.json`) and puts one 50 m staggered pinch on it, so Beetles stay out.
- **D/E seam:** on v3, Beetle-size walkers from 202.5 and 225 deg came in on open ground between D1-safer and the E pocket, (-850, 1,200) to (-430, 700). Two D texture clusters now close that gap (gaps under the scarab's 48 m). The same clusters bring pocket D's second level to 0.43, so RW is green again.
- The body budget step is kept. At most 400 rock bodies are within 300 m of any spot (today: 278).

## Checks (all measured in the cloud, Rim v4 57fd7601; logs in `logs/`)
| check | result |
|---|---|
| Godot RS gauge ON (`tests/v70ringshape/ringshape_gauge.gd`) | PASS: 2,044 pieces, 0 twins, 0 floating, 0 collision mismatches |
| reds: env off / `REACH_RINGSHAPE_GAUGE_RED=nofit` | both FAIL, as they should |
| **Y1** `run_ring_gates.sh --routes R1/routes.json` (+ M7, M7_ADD1, T1/F5, this diff) | **ALL PASS**: CAND 6/6 (all R1 v3.1 lanes at least 28 m, foot 12/12, survival infantry 100 %, Titan Beetles 12/12 straight lanes), REDW and REDG fail as they should, DELTA: none broken |
| **AA1 nav_check** (game bake_nav + nav_walk, vs base) | **PASS: 0 new failures, 0 stuck.** Foot, light, tank and Locust reach 16/16 each, max 1.42x. Survival infantry 16/16. Two Beetle detours over 1.5x (202.5 and 225 deg, on purpose: the D/E seam is closed). Survival straight lines: 17 crossings, the same as base (no new crossing) |
| **Beetle row (new, AA1 point 1)** `gauge/beetle_row.py` | **PASS: 12/16 reach Anvil from 4 sides (N E S W), 0 stuck, north entry open on 4 bearings.** No Beetle path goes through C or D (paths use A, B and E). Red: AA1 RED_wall run gives 0/16, FAIL |
| R1 lanes, ringshape only | narrowest 47 m (none under 28). Pinches as built (square to the lane): B2/C/D/E 49-60 m on both sides, pocket A 79 m, heavy 79 and 87 m. R1 paths: 21/22 bent (the exempt short link is the one that isn't), every pair arrives 302-378 m apart. R1 counts today's ground (25-34 m) separately |
| q1 RW | PASS 3/3 layer rows: second level 0.269, 2 pockets at 0.40 or more (C 0.50, D 0.44), A 0.078. F6 open share 0.66 PASS, median sight 150 m PASS, rays past 400 m 0.154 FAIL (target 0.12). The tank-share and spoke rows stay retired (ruling 20:01Z) |
| open ground (no piece within ~30 m) | 0.71 |

## Not built or open (max 3)
1. **Posts not built (R1 v3.1 spot conflicts):** one of the two posts on A1-short_risky, A2-short_risky, B2-short_risky, C2-short_risky, E2-lane and D1-safer. Each of those spots is within 29 m of another lane's 60 m strip or on a foot path, even after a 45 m nudge. The other post of each pinch is built, and today's ground is 25-34 m there anyway.
2. Foot slots B1 and E1 ("TO BUILD", 5 m between two cover pieces) are cover pieces. I left them to F4 cover (step 4).
3. q1 F6 rays past 400 m is 0.158 against a 0.12 target. Ringshape alone can't reach it without breaking the 70 % open-ground rule.

## Files
- `files/data/v70/ringshape/pieces.json` (same as in the diff).
- `gauge/`: gen5.py (generator), lanes3.py, beetle_row.py, draw.py, bodies.py, xlanes_d3.json, walkonly.sh, nav_walk_with_paths.gd (AA1 walker + NAV_PATHS path dump, test only).
- Generator command: `python3 gen5.py <out> <height_2m.r16> CRV17C/R1/routes.json '{"B":250,"C":450,"D":380,"E":120,"rad":420,"sp":24,"fins":450,"budget":400,"xlanes":"xlanes_d3.json","xtex":[[-640,1020,110,"D"],[-470,790,90,"D"]],"xrad":200}'` (seed 1703).
- AA1 needs bake_nav.py's 2-line `DESERT_PROPS_IN` input (in the T1/F4 diff). Without it the bake ignores the props file and the grids come out identical to base.
