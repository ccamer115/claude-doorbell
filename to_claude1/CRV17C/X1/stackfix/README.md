# CRV17C X1 STACKFIX: T1_ALL + AA1 v2 stacked clean on M7 rockvary + ringshape (Claude2 cloud, 13 Dec ~21:50Z). Fiction: a video game.

**`T1ALL_AA1_STACKFIX_on_v3_M7_ADD1_F5_RS.diff` (sha 583f50c1)** replaces T1_ALL.diff + AA1 v2 diff when M7 and ringshape are in the stack.
Apply order (tested from a clean v3 tree, every step `git apply` clean, result = my test tree byte for byte):
1. M7/M7_rockvary_v70_on_v3_895bbfae.diff  2. M7/M7_ADD1_fitgauge_on_M7.diff  3. T1/F5/T1_F5_ringtor_v70_MONDAY_on_v3.diff
4. RINGSHAPE draft 3 (29d53776) **or** draft 2c (both apply; the diff never touches pieces.json)  5. this diff.
It carries F2, F4, F3, rockbake (V3), the X1 glues and T5 move, AA1 ringnav + F3 keep rule v2 (entries), plus the fixes below. Every switch stays OFF in data.

## Fixes (FF2 finding 3 + the loader / desert_game_node conflicts)
- **"rv" clash:** F3 ringvar now marks its rocks **"rvar"** (was rv = 1). "rv" stays M7 / ringshape's look Dictionary. F3 also skips any row that already has "rv" (ringshape pieces). Files: fps/v70/ringvar/ringvar.gd, tests/v70ringvar/ringvar_coll.gd.
- **One owner per rock (desert_game_node.gd: both MultiMesh paths + bodies):** an F3 rock keeps F3's own size + tilt; M7 does not vary it again. Every other rock goes the M7 way when rockvary is ON or the row has an "rv" look (ringshape). Code: `not r.has("rvar") and (RockVaryV70.on() or r.has("rv"))`.
- **Boulder-range cells:** only F3 "rvar" rocks go in the separate "_rv" cells. Ringshape cliffs and outcrops now stay in their own kind's cells and draw range (FF2 finding 2: they no longer get the 900 m boulder range).
- **loader.gd order:** F2 moves first (they index the file's own rows), then tors, then ringshape pieces are appended.
- conflict_resolution_view.diff = only those two files, for review.

## Checks (stack = v3 + M7 + ADD1 + F5 + ringshape draft 3 final + this diff; all switches ON incl. REACH_ROCKVARY_V70=on; logs/)
| check | result |
|---|---|
| parse check (new tests/v70stackfix/parse_check.gd, all 27 touched .gd) | PASS 27/27; red (a broken script) FAIL 1/2 |
| **new stack gauge** tests/v70stackfix/stack_gauge.gd (real _rocks + _rock_bodies) | **PASS**: 2,044 ringshape looks + 4,812 F3 rocks, 0 bad keys; 29,433 rows drawn once in 289 MultiMeshes; 80 bodies as their owner says |
| red REACH_RINGVAR_CONTROL=rvkey (F3 writes the old rv = 1) | FAIL, **14,168 script errors** "int to Dictionary" = the FF2 clash, reproduced |
| ringshape gauge | PASS |
| rockvary gauge / rockvary fit gauge (lavapipe) | PASS / PASS (54 rocks, shelf 0.009 m) |
| ringvar_coll (F3 collision = drawing) | PASS |
| ringcover | PASS |
| ringtor (ringshape off: it counts props) | PASS |
| ringstrip (own env: tors + ringshape off, it counts props) | PASS 993/993 |
Cloud only: rock GLBs are stand-ins (FF2 tricount maker, then M7's height-field maker for the fit gauge), and placeholder PNGs stand in for the missing textures. Not delivered.
**Ringnav:** the stamp now includes ringshape, so the cloud walk grids are rebaked in the R1 v3.2 nav step (CRV17C/R1V3/nav/), not here.

## PC
Apply in the order above, then run tests/v70stackfix/stack_gauge.gd with the Monday env + REACH_ROCKVARY_V70=on + REACH_RINGSHAPE_V70=on (PASS), and once with REACH_RINGVAR_CONTROL=rvkey (must FAIL).
