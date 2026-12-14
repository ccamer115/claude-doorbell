# J-20261214-37 Q4: GG1 harness (REFILL 23) CONFIRM-CLOSE, plus stamptri rebased onto PC main 3b73c817. REFILL 28 already closed as J-38. Fiction: a video game.
Status: CLOSED. The harness was built 13 Dec 21:35Z (CRV17C/GG1/: 8 checks, each red failing). It was run on the real DD1 patches (GG1/dd1/, ALL PASS) and on the final ring (DD1/placed: GG1 ALL PASS).
New today: **stamptri_v70 and the GG1 tests are NOT on main 3b73c817.** The old diff (7b778634) no longer applies there, because farsafe_v70 added a line in terrain.gd load_map. Rebased:
- `GG1_STAMPTRI_and_TESTS_on_main_3b73c817.diff` (sha256 starts 8438d5d3) touches only stamptri's files: data/v66/desert/desert.json (flag stamptri_v70 ON), sim/v66/desert/terrain.gd, tests/v70gg1/*, and tests/v70navcheck/nav_walk.gd (the AA1 walker, test only). It is a 3-way merge with no conflicts.
- Rerun ON PC main 3b73c817 + this diff (Rim v4 57fd7601, synth_pass patches = terrace E + ravine C):
  - CHECK 1 switch OFF: ground hash c721d050 = c721d050, 0 laid: PASS. Red GG1_CONTROL=ignore_switch: hash changes, 2 laid: FAIL.
  - CHECK 2 in all 3 lay orders (before, after, cached): 160,418 rays, 0 TERRAIN, 0 DRAWN, 0 m seam added: PASS.
  - Red REACH_STAMPTRI_V70=off: 518 TERRAIN mismatches, max 0.602 m: FAIL. Red off-grid patch: 985 DRAWN mismatches, max 0.556 m: FAIL. Both match 13 Dec to the digit.
- Effect on main today: none. Nothing on main lays a Terrain.stamp patch, so the code is unreachable; see J-38. It starts to matter when pieces_v70 or ringshape ground patches go ON.
- PLAY_SAFE: `set "REACH_STAMPTRI_V70=off"`. Frame cost: none (sampler only, inside patches only).
- Checks 0/3/4/5 are data-only (gg1.py). They are tree-independent, so the 13 Dec results stand. Check 6 (real hull) still needs the PC's LOD1 trimesh bake.
