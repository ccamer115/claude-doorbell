# Refill 17 steps 3-4 on R1 v3: F2 v3 + F4 v2 (Claude2 cloud, 13 Dec ~21:00Z). Fiction: a video game.
Input: R1 v3 `CRV17C/R1/routes.json` (sha a5b016f2..., 20:39Z), ridgefix props, Rim v4 heights 57fd7601.
**Rerun owed on R1 v3.1 and on ringshape draft 3** (each tool runs in under a minute; same commands below).
Both stay DEFAULT OFF (terrain switches). No scale is set by either tool: F2 only moves rocks, F4 places unscaled boulders,
so the 20:29Z rule (scale <= 1.0 near entries, within 40 m of R1 lanes, in heavy gates) holds for both.
**Flag:** M7 rockvary_v70 still gives every rock its own rv size; when M7 is ON, moved F2 rocks in those zones get scaled by rv. M7 needs the same <=1.0 clamp there (not done here).

## Step 3: F2 v3 (ringstrip_v3.py, rocks off the R1 v3 lanes and foot strips)
| measure (on R1 v3 routes) | today | F2 v2 delivered | **F2 v3** | F2 v3 no-spokes |
|---|---|---|---|---|
| rocks in 28 m vehicle corridors | 72 | 177 | **26** | 22 |
| rocks on 6 m foot strips | 112 | 111 | **18** | 14 |
| foot hops over 54 m | 37.9 % | 49.6 % | 46.7 % | 45.9 % |
| rocks moved / clumps | - | - | 1,136 / 303 (2-6) | 708 / 201 |
| survival Beetle lines crossed (r+0.5 m) | 0,135x3,157.5,180x2,315 | **67.5**,180x2,315 | 157.5,180x2,315 | 135x2,157.5,180x2,315 |
- PASS: 26 corridor rocks, under the 206 bar (the bar was on R1 v2; on v3 routes today's ground has 72, and F2 v3 is still well under that).
  The 26 left are rocks F2 never moves (landform pieces 8 m+, or outside 300-2,000 m).
- **Beetle keep (AA1 ENTRY KEEP v2, coordinator 20:40Z):** no F2 site within 24 m + clump radius + rock half-size of any of the 16 survival Titan Beetle lines (r 475 spawn -> r 160, straight, as AA1 nav_walk.gd). Closest placed rock edge: 29.8 m. The 67.5 deg block from F2 v2 is gone.
  The lines still crossed are rocks already there today (F2 v3 moves some of them off). **Red:** `--beetle_keep -100` puts 9 placements within 24 m (closest 1.3 m) = FAIL as it should.
- Heavy gates: F2 v3 also places nothing inside Kilo / Hamlet Heavy Gate (`--gates routes.json`, design width / 2 + 10 m).
- Option: `--no_spokes` stops clearing the old straight cover_plan spokes (R1 lanes replace them). It moves 708 rocks instead of 1,136, keeps more cover, and gets 22 corridor rocks. **My pick for the PC run: no-spokes**, unless the old spokes are still wanted clear.

## Step 4: F4 v2 (f4v2.py, cover clumps on the R1 v3 foot cuts)
| | on F2 v3 | on F2 v3 no-spokes |
|---|---|---|
| clumps / boulders | 281 / 884 (cleat 542, sail 211, table 131) | 275 / 853 (cleat 535) |
| triangles added (full detail) | +1,022,832 | +984,600 |
| foot hops over 54 m (F4's own measure) | 1.1 % | 0.5 % |
| hop p90 / max | 22 m / 94 m | 22 m / 94 m |
| in lane strips / foot strips / heavy gates | 0 / 0 / 0 | 0 / 0 / 0 |
| closest rock to a Beetle line | 24.0 m | 24.5 m |
- Crouch rock (cleat, 1.4 m) is the one nearest the path; the other 1-4 go on the side away from the nearest lane.
- **Hops still over 54 m are all within r 330-460 m, where the foot cut runs ON a survival Beetle line** (E3 94 m, B2 66, E4 64, A3 58): the 24 m Beetle keep wins there. One more: D1 154 m in r1check's measure is at r 2,088 m, outside the ring (route start).
- Draw calls: ~0 new (rocks are 1 MultiMesh per kind per 2,048 m cell). Cost is triangles + bodies. **PC frame row owed** (F4 ON vs OFF, perf_game walk), and a nav re-bake (bake_nav.py with DESERT_PROPS_IN) before ringcover_v70 can serve it.

## Commands (tree = any tree with data/v68/ridgefix + data/v70/ringstrip.json)
```
python3 -I ringstrip_v3.py --tree <tree> --height height_2m.r16 --lanes lanes_r1v3.json --gates routes.json [--no_spokes] --out moves.json
python3 -I f4v2.py --tree <tree> --height height_2m.r16 --routes routes.json --moves moves.json --out f4v2.json
python3 mkpkl.py moves.json x.pkl; python3 r1check.py   # needs the P2 today pickle; gaps.py <f4v2.json> <moves.json> lists hops over 54 m
```
lanes_r1v3.json = routes.json polylines as ringstrip lanes (vehicle/foot). Files: tools, moves_r1v3*.json (F2), f4v2_on_*.json (F4 props_add), r1check_v3.json.

## RERUN on R1 v3.1 (routes sha eec50f69, 13 Dec ~21:10Z) -> v31/. Same tools and commands. **Use these, not the v3 files above.**
| measure (on R1 v3.1 routes) | today | F2 v3 | **F2 v3 no-spokes** | + F4 v2 (on no-spokes) |
|---|---|---|---|---|
| rocks in 28 m vehicle corridors | 72 | 17 | **15** | 15 (F4 adds 0) |
| rocks on 6 m foot strips | 112 | 18 | 14 | 14 |
| foot hops over 54 m | 38.8 % | 55.2 % | 51.9 % | **1.7 %** (F4's own measure 1.4 %), p90 24 m |
| moved / clumps | - | 1,167 / 312 | 757 / 211 | F4: 270 clumps, 826 boulders, **+951,552 tris** |
| F2 or F4 placements within 24 m of a survival Beetle line | - | 0 (closest 29.1 m) | 0 (31.3 m) | 0 (F4 closest 24.2 m) |
- Step 3 PASS (15-17 corridor rocks vs the 206 bar). Heavy gates: 2 seen, 0 rocks inside.
- Hops still over 54 m (F4 on no-spokes): E3 118 m, B1 104, B2 64, C1 60 all sit at r 323-390 m ON a survival Beetle line (24 m keep wins); A2 58 m at r 1,045 m is where the foot cut runs 4 m from a vehicle lane (lane strip wins).
- F4 v2 on F2 v3 with spokes: 274 clumps / 843 boulders / +972,216 tris, hops over 54 m 1.95 %.
- Still owed: rerun on ringshape draft 3 when it lands; PC frame row + nav bake.

## FINAL: R1 v3.1 + ringshape draft 3 (pieces.json sha f11b8206, 13 Dec ~21:25Z) -> v31/*d3*. **These supersede the v3.1-only files.**
Both tools now take `--extra_props <ringshape pieces.json>`: F2 puts no clump within a piece's half-size + 7 m clump radius + 4 m + 2 m; F4 treats every piece as an existing body (no overlap) and as cover (a piece already covers a hop).
| measure | today | today + d3 | F2 v3 + d3 | **F2 v3 no-spokes + d3** | + F4 v2 (no-spokes) |
|---|---|---|---|---|---|
| rocks in 28 m vehicle corridors | 72 | 72 (d3 adds 0) | 17 | **16** | 16 (F4 adds 0) |
| rocks on 6 m foot strips | 112 | 120 (d3 +8) | 29 | 26 (8 are d3's) | 26 |
| foot hops over 54 m | 38.8 % | 39.0 % | 51.0 % | 50.7 % | **2.0 %** (F4's own 1.7 %), p90 24 m |
| moved / clumps | - | - | 1,149 / 310 | 740 / 206 | F4: 252 clumps, **768 boulders** (cleat 480), **+885,024 tris** |
| within 24 m of a survival Beetle line (F2/F4 placements) | - | - | 0 (28.7 m) | 0 (28.8 m) | 0 (24.2 m) |
- Step 3 PASS: 16 corridor rocks (bar 206). 0 F2/F4 rocks in the heavy gates (F4 refused 580 gate spots) or on a ringshape piece.
- Leftover hops over 54 m: E3 118, B1 104, B2 64, E4 64, C1 60 (all at r 323-390 on Beetle lines, the 24 m keep wins) and A2 58 (foot cut 4 m from a lane).
- Ringshape's foot slots B1/E1 ("TO BUILD", 5 m gap between two cover pieces) are not built as slots by F4 v2; F4 clumps cover those cuts by the 20 m measure.
- Defaults OFF. Scale: none set (20:29Z rule holds); M7 rv clamp still owed. PC: frame row (FF2 table) + nav bake.

## FIX 21:45Z (R1V3 sheet: F4 broke Beetle paths): entry keep + Beetle-path keep -> v31/*d3* REPLACED (same names)
- New in BOTH tools (`--entries v31/entries_aa1.json --beetle_paths v31/beetle_paths_d3.json`):
  - entry keep: no rock within 150 m of AA1's 25 ring-edge entries (F2: +clump radius and rock half);
  - Beetle-path keep: no rock within 30 m (scarab half-width 24 m + 6) of any of the 12 Beetle-size walker paths that reach Anvil on ringshape draft 3 alone (RINGSHAPE/draft3/logs/aa1_walk_paths.json).
  - F2 got the same keeps. The old F2 had 48 moved rocks within 150 m of an entry and 20 within 30 m of those paths.
- F4 v2 on F2 no-spokes: **222 clumps, 689 boulders** (434 cleats), **+794,520 tris**.
  - Entry min 150.5 m. Beetle path min 30.1 m. Beetle line min 24.7 m.
  - 0 F4 rocks within 90 m of an entry (was 17).
- Corridor rocks 17 (PASS). Foot strips 26.
- **Foot hops over 54 m: 5.7 %** (was 2.0 %), p90 30 m. The trade:
  - the first ~150 m of each foot cut at the ring edge is bare (C2 178 m, E4 172, D1 156, D2 138, B1 136, A2 136, C1 130, B2 118 at r 1,900-2,035);
  - D1 156 m (r 1,004) and B2 112 m (r 1,457) sit on Beetle paths;
  - E3 118 m and B1 140 m are on survival Beetle lines near Anvil.
- Option, if the bare entries matter: shrink entry_keep to 90 m (the 20:29Z number). Not done: the ask was 150 m.

## R1 v3.2 (routes 2db1053a, beetle_lines c522bb49, 13 Dec ~21:55Z) -> v32/. **CURRENT: use v32/, not v31/.**
- The check found the v31 files needed a patch. They had 0 rocks in the v3.2 heavy gates, but 35 F2 and 26 F4 rocks sat within 40 m of the v3.2 Beetle lines.
- Rerun (no-spokes):
  - lanes from v3.2 routes;
  - gates = v3.2 Kilo (711,-462) and Hamlet (-803,283), 78 m, kept by half width + 10 m;
  - Beetle keep 40 m from beetle_paths_v32.json (the 6 v3.2 beetle_lines + the 12 AA1 walker paths on draft 3);
  - entry keep 150 m; ringshape d3 pieces kept.
- F2: 737 moved / 204 clumps. 0 in gates, 0 within 40 m of a Beetle line.
- F4: 213 clumps, **657 boulders** (426 cleats), **+754,776 tris**. Gates 0, Beetle lines min 40.1 m, entries min 150.5 m.
- Corridor rocks 17 (PASS). Foot strips 26.
- Foot hops over 54 m: 7.8 % (p90 34 m). The 150 m entry keep and the 40 m Beetle keep leave those stretches bare.
