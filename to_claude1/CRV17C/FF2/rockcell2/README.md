# CRV17C REFILL 32 ROCK STACK: rockpal_v70 (K5 palette) + rockfar_v70 (far shape) on rockcell_v70 cand 1. All DEFAULT OFF. Claude2 cloud, 13 Dec ~23:59Z. Fiction: a video game.

## Result (ALL set = ringshape + ringvar + ringstrip + ringtor + F4 v33; worst of the 5 FF2 views; visible + shadow; LOD0)
| arm | rock draws | triangles | worst appear/vanish in one 0.67 m step | hard pops |
|---|---|---|---|---|
| today | 149 | 17.38 M (nothing drawn near Anvil) | 719 | 5,137 |
| N2 | 416 | 6.50 M | 76 | 0 |
| cand 1 (512 m + per-rock fade) | 281 | 10.11 M | 12 | 0 |
| cand 1 + K5 | 214 | 10.14 M | 12 | 0 |
| cand 1 + far | 433 | 6.16 M | 12 | 0 |
| **cand 1 + K5 + far (combined arm)** | **339** | **6.21 M** | **12** | **0** |
| cand 1 + K4 (alternative palette) | 190 | 10.02 M | | |
| cand 1 + K4 + far | 283 | 6.20 M | | |

- **The combined arm beats N2 on every count:** 77 fewer draws, 0.29 M fewer triangles, worst pop step 12 vs 76. Every arm is under the 600-draw bar. Per-view and per-rock-set numbers are in `ROCKSTACK_TABLE.md`.
- **Far shape, measured:** in the worst view cand 1 goes from 10.11 to 6.16 M triangles (**-3.95 M**; the REFILL 24 estimate was 3.8 M). It costs draws: with 256 m far cells, +152 alone and +125 with K5, because big kinds get smaller cells and a far twin.
- **Palette:** with sizes kept, K5 cuts cand 1 from 281 to 214 draws. The REFILL 24 count-only 195 swapped cliffs into outcrops. Keeping each size class costs ~19 draws. **K4** (boulder 2, outcrop 1, cliff 1) reaches **190**, and its data is ready in `tool/rockpal_K4_alt.json`. Your call: K5 is the data default as asked.
- **One thing to look at on the PC: far-shape swaps.** A big rock's swap to its far shape happens per 256 m cell: the two cells cross-fade over 40 m and the rock stays drawn. Up to 149 rocks swap in the same step on the S chord (88 on W-E).
  - 128 m far cells bring that to 70-74, about N2's appear/vanish bursts, but cost 558 draws (too close to 600).
  - So 256 m is the default, and the swaps are listed apart from pops. The PC eye check decides.

## Switches
- **rockpal_v70** (`fps/v70/rockpal/rockpal.gd`, `data/v70/rockpal.json`, generator `tools/desert/rockpal_gen.py`; env `REACH_ROCKPAL_V70=off|on`):
  - Each ring pocket (A shelf, B neck, C canyon, D butte, E wreck field, R ring edge; from ringshape d3.1's own pocket tags on a 100 m grid, r 300-2,000 m) keeps its own most-used shapes per size class: boulder 2, outcrop 2, cliff 1.
  - Palettes: every pocket keeps sail + cleat boulders. Outcrops: A and R keel + stair, B to E stair + saddle. Cliffs: A, E and R ramp, B and D brow, C flute.
  - Any other shape becomes the same-class palette shape nearest in size. The rock's `dim` is rescaled with it, so its body matches what is drawn. Ringshape pieces follow it, since they are in the same props list.
  - 1,625 of the ALL set's ring rocks change (today's set: 1,273).
- **rockfar_v70** (`fps/v70/rockfar/rockfar.gd`, `data/v70/rockfar.json`; env `REACH_ROCKFAR_V70=off|on`, `REACH_ROCKFAR_SHAPE=lod|blob`). It needs rockcell on.
  - Big kinds (8 m or more: outcrops, cliffs, the big ringshape/F3 masses) use 256 m cells, each with a far twin.
  - The full cell shows while the camera is within 600 m + half the cell diagonal of the cell centre, so no rock nearer than 600 m is ever far-shaped. Past that the far twin takes over, cross-fading over 40 m.
  - The far twin casts no shadow and keeps the per-rock fade.
  - Far shape: the kind mesh simplified at load to the coarsest LOD at or above 240 tris (ImporterMesh.generate_lods; the gauge sphere went from 4,224 to 264). Fallback: a 242-tri rounded block in the kind's box.
- **rockcell_v70** is unchanged from REFILL 24 (`CRV17C/FF2/rockcell/`, diff dcfbcf70).

## Gauges (`gauge.txt`); each was seen failing once
- `tests/v70rockpal/ri_rockpal.gd` (headless): RP-1 every ring rock is in its pocket palette of 4-6 shapes; RP-2 the class is kept; RP-3 the body size follows the shape; RP-4 rocks off the ring are untouched. PASS on both trees. Red `REACH_ROCKPAL_V70=off`: RP-1 FAILS (pockets draw 8-9 shapes).
- `tests/v70rockfar/ri_rockfar.gd` (renderer): FR-1 full mesh at 20 m; FR-2 only the far shape at 400 m (792 tris vs 12,672); FR-3 the far cell casts no shadow; FR-4 the far shape stays inside the box. PASS. Red `REACH_ROCKFAR_CONTROL=same`: FR-2 FAILS.
- `tests/v70rockcell/ri_rockcell.gd` (REFILL 24): PASS; red `lightcam` FAILS.
- **Pop gauge** `tests/v70rockcell/pop_gauge.gd` + `pop_run.sh` + `pop_compare.py`:
  - The real `_rocks()` build is read node by node (range, margin, fade mode, per-rock fade numbers, each instance's spot and size).
  - Two drive lines at 40 m/s with 60 steps/s (0.667 m): W-E through Anvil, and the S chord at z = 700.
  - It counts per step the rocks that change state (hidden / fading / full), the HARD pops (hidden to full with no fade) and the far-shape swaps.
  - PASS = hard pops and the worst step no worse than N2: COMBO and C512 PASS on today's rocks and ALL. Red: TODAY vs N2 FAILS (881 rocks pop in one step on the S chord today).
  - Model limits: fade bands are taken as [end, end + margin]; the frustum is ignored.

## Diffs
- `ROCKSTACK_ALL_rockcell_rockpal_rockfar_on_v3_M7_ADD1_N2.diff`: all three switches + gauges, one diff. Base v3 (84bd005e) + M7 + M7_ADD1, then N2 with `--3way`; `git apply --check` is clean.
- `ROCKSTACK_rockpal_rockfar_on_rockcell.diff`: the REFILL 32 part only, on top of the REFILL 24 rockcell diff (clean).
- **Stack apply** (ringshape/ringvar trees): desert_game_node has 4 small hooks. Apply with `--3way` or by hand, as in the count tree:
  - RockPal goes right after `RingVar.apply(...)`, before `var by_mesh := {}`;
  - the far cell-size line goes under `cell = RockCellV70.cell_m()`;
  - `add_far` goes after `add_child(mmi)` in `_rock_cells_of`;
  - plus the two consts.
- `PLAY_SAFE_lines.txt`: 3 off lines.

## Files
`ROCKSTACK_TABLE.md`, `PC_ROW_rockstack.md`, `gauge.txt`, `pop/` (pop JSON per arm, run and compare logs, far-cell 512/256/128 pop runs), `out/` (FF2 JSON and logs per config), `tool/` (count runner, table script, run32.sh, K4 palette).

## Not done here
PC frame time, the look check, and a nav rebake before any ON. The cloud far-shape counts use the 242-tri block (stand-ins can't be simplified); the real LODs may land a little above 240.
