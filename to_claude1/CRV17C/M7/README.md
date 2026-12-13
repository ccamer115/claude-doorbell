# CRV17C M7: ROCK VARIETY LEVERS (rockvary_v70). MONDAY, ON in data. Claude2 cloud, 13 Dec ~19:05Z. Fiction: a video game.

Base: 8d973774 + main 895bbfae + I5 v3 (61f92b37). `M7_rockvary_v70_on_v3_895bbfae.diff` applies clean (`git apply --check` on a fresh tree). 4 files, +331 lines, nothing deleted. No binaries, no new art. Overlay copies are in `files/`.

## What it does (switch rockvary_v70, data/v70/rockvary.json, ON; env REACH_ROCKVARY_V70=off is the red and the off path)
L5 found that 97.6% of the 27,527 Rim rocks are 3 boulder meshes, always at scale 1.0 and always upright, and 40% have a same-mesh twin within 10 m. On, every boulder (longest side under 8 m) gets:
1. **Its own size**: 0.72 up to a cap.
2. **A shape family**: normal; slab, wider and lower, 25%; or tall, narrower and higher, 20%. These are the "extra variants", made from the same meshes with no new art.
3. **A tilt** of up to 8° about a random level axis, sunk so the lifted edge stays in the sand.
4. **A size order in clumps**: in 18% of the 16 m cells, one boulder is the "hero" at full allowed size and its mates stay at 0.92 or below. This gives the bigger-rock-with-smaller-ones look from MAPSTUDY-2 (Boulder Beach: rocks in groups of 2-3, palms about 3; corrected 13 Dec, the map has 47 rocks + 443 palms).

All values are an integer hash of the rock's x/z: the same on every machine and every boot, with nothing stored.

**Safety:**
- No rock moves in x/z.
- No rock grows (size plus tilt lean) by more than **0.5 m per side**. The walk grids were baked from these footprints plus a half-cell pad (bake_nav.py), so the AI walk grids, cover plan and nav files are unchanged and need no rebake.
- Collision follows the drawn rock (Costa's no-invisible-walls rule). The body takes the same yaw, tilt and sink. The rockfit height field is scaled the same way (one shared shape per mesh and height ratio, ratio snapped to 0.02). The old box is scaled the same way.
- Same meshes and same rockcell keys, so the same MultiMesh count and the same draw calls.
- Outcrops and cliffs are untouched.

## Gauge (tests/v70rockvary/rockvary_gauge.gd, headless, cloud Godot 4.7.2)
`godot --headless --path . -s tests/v70rockvary/rockvary_gauge.gd` checks the Rim props and the old desert props, using the same functions the game calls.

| Row | ON (data) | RED (env off) |
|---|---|---|
| RV-1 variety: distinct (mesh, size, height, tilt) buckets | **608** Rim / 602 old (base 9). Same-look twin within 10 m: 0.7% | **FAIL**: 9 buckets, twins 40.1% (matches L5's 40%) |
| RV-2 draw calls: x/z unchanged, so the same rockcell keys | PASS: 0 moved, 242 = 242 cells | PASS |
| RV-3 walk grids: worst growth per side | PASS: 0.500 m at the 0.50 m cap | PASS: 0 |
| RV-4 collision = drawn (box + rockfit field + body tilt, every 97th rock) | PASS: 0 of 284 mismatched | PASS |
| RV-5 off path = base expression for every rock | PASS: 0 differ | PASS |
Logs: gauge_on.txt (exit 0), gauge_red_env_off.txt (exit 1). `--check-only` on rockvary.gd and desert_game_node.gd gave no parse errors (only the expected missing .so lines).

## Not done, and why
- **Lanes kept clear: not applied** (lane_clear_m is 0 in data). The routes in cover_plan.json are 22 straight POI-to-POI lines, not walked paths. The cover plan puts boulders along routes on purpose (route_gap_m). Removing rocks would leave walk-grid holes with no rock in them and take away AI cover. For scale, 322 Rim rocks sit within 3 m of a straight route line. This needs real route polylines and a cover/nav decision; it is a good next job with a rebake.
- **New boulder meshes**: none were made. New meshes have to come from the real Astra kit by decimate or damage (art rule). The two shape families above are the cheap stand-in.
- **In-game look and real draw count**: the cloud has no rock .glb files and no .so, so the desert can't be drawn here. Laptop check: run the desert row (Rim ON) twice, once normal and once with REACH_ROCKVARY_V70=off, and compare the RockCell_* node count (it should be equal) and a still from the same spot. The look is Costa's and Astra's call.
