# GG1 on DD1 pieces (CRV17C/DD1 pieces_v70_on_MONDAY_e00f0db7.diff, sha 64795c56) with stamptri_v70 under it

Fiction: a video game. Claude2 cloud thread, live thread COUNT 1, 13 Dec ~22:20Z.
Tree: q2 + GG1 (stamptri 7b778634, GG1_TESTS, bake_nav PROPS_IN) + the DD1 diff (it applied with git apply -3, rc 0, on top of stamptri). Real Rim v4 height 57fd7601, Godot 4.7.2 headless.
The 6 DD1 patches came from data/v70/pieces/pieces.json and were exported to `dd1_patches.json`. They were laid by the game's own `Pieces.lay_ground()` through `gg1_pieces_layer.gd` (GG1_ENTRY).

## Result per check
| Check | Result |
|---|---|
| 0 FORM (dx 2 m on node grid, yaw 90-multiple, edge dh 0) | **PASS**. All 6 patches have dx 2, yaw 0, edge 0.000 and are on the node grid. **No rule breaks.** |
| 1 switch OFF identical | **PASS**. pieces_v70 is OFF in data: 0 patches, ground hash c05fcf4a -> c05fcf4a. |
| 2 collision = drawn = sampler, lay orders before / after / cached | **PASS x3**. 303,822 rays, 0 terrain mismatches, 0 drawn mismatches, seam 0.000 m. |
| 3 POI clearance | **PASS** |
| 4 TERRACE design rules | **FAIL** (design numbers, not a ground bug). Terrace B run 152 m, E run 148 m (want <= ~120). There is no tank ramp on B, C or E: the widest Wraith-slope crossing is 2 m, 4 m and 0 m (want >= 10). Steps are 2.75 m and both ends are open on foot. |
| 5 RAVINE design rules | **FAIL** (design numbers). The floor on B, C and E is 6-12 m wide (want 4-8). Depth is 2.5 m, length 88 m, both ramp ends are walkable, and the climb-out gap is 2-4 m. |
| 7 nav (AA1 nav_check on the stamped height vs base) | **PASS**. NAVCMP: 0 new failures, 0 detours over 1.5x. The 13/112 unreachable walkers (mostly beetle_walker) are the same on base. |
| 6 hull | not run (no HULL piece in GG1 terms; DD1's walk-under hull has its own gauge) |

The harness line "GG1 ALL RESULT FAIL" in run.log comes from checks 4/5. It also comes from a harness bug in the first check 2 run: gg1_ground.gd looked the stamps up as "ringshape:<id>", but DD1 lays them as plain "<id>", which gave 6 misses and 0 rays. I fixed it with env GG1_ID_PREFIX (`gg1_ground_id_prefix.diff`, tests only), and the check 2 rows above are the rerun.

## Reds (check 2, after order)
| Arm | Terrain mismatches |
|---|---|
| stamptri ON + DD1 tri (shipped) | 0 |
| REACH_STAMPTRI_V70=off (DD1 tri alone) | 0 |
| REACH_PIECES_V70_CONTROL=bilinear (stamptri alone) | 0 |
| **both off** | **1,650, max 0.458 m (FAIL, as it should)** |

**Overlap:** DD1's per-patch `tri` and stamptri_v70 each fix the same mismatch on their own. With stamptri ON, **DD1's own bilinear red no longer fails** (its README's 270 was measured without stamptri). The red has to turn both off. You could keep one fix and drop the other; I'd keep stamptri, because it covers every stamp and not only pieces. That is for the author or Claude1 to decide.

## Files
c1/c2_*/red_* txt+json, data.txt + gg1_data.json (checks 0/3/4/5), c7.txt (nav), run.log, dd1_patches.json, gg1_pieces_layer.gd, gg1_ground_id_prefix.diff. The stamped .r16 is kept out of sync.
