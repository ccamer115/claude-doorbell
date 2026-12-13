# CRV17C REFILL 24 ROCKCELL: rockcell_v70 (one switch, mode c512 | c1024), DEFAULT OFF. Claude2 cloud, 13 Dec ~23:00Z. Fiction: a video game.

## Verdict
- **Recommendation: candidate 1 (512 m cells + per-rock fade).** All three candidates are under the 600-draw bar in every view.
  - Candidate 1 draws fewer than N2 in the worst view of every rock set: ALL 282 vs 416, today 121 vs 195.
  - It sends more triangles than N2: ALL 10.1 M vs 6.5 M LOD0. It draws the boulders near Anvil that today's 2,048 m cells never draw, and each rock fades on its own at 925-1,100 m.
- **Candidate 2 (1,024 m) is not worth it.** It saves only 26 more draws (256) but sends 21.4 M triangles. Each cell's range covers the whole 1 km box, so many faded rocks still send their vertices.
- **Best mix (estimated):**
  - cand 1 + palette K=5 + a far shape gives about 195 + 160 = ~355 draws and ~6.2 M triangles.
  - That is fewer draws than N2 for about N2's triangle count, and it keeps the per-rock fade.
  - The palette and far shape are costed only, not built.
- **Shader fix found while testing:** in the shadow pass, Godot's CAMERA_POSITION_WORLD is the LIGHT's camera, so the first fade shader hid every rock shadow (0 shadow pixels vs 1,229 in the control). The shader now measures to a global value, `rockcell_cam_v70`, which a small tracker node sets to the player camera every frame. The gauge shows 1,221 vs 1,229 pixels; the red, `REACH_ROCKCELL_CONTROL=lightcam`, gives 0 and FAILS.

## What the switch does
- Off (data `rockcell_v70` false; env `REACH_ROCKCELL_V70=off`) leaves the code path exactly as N2/today. The parse check in the full tree reads mode `""`.
- `REACH_ROCKCELL_V70=c512` or `c1024` (or `on` = data mode c512) puts boulder kinds and ring "rv" cells in 512 m or 1,024 m cells. Mode wins over N2 for those kinds.
  - Cell range end = the kind's fade end at 2x scale (M7 rv) + half the cell box's diagonal. That is at least the ruled 900 m + half the diagonal, so nothing near Anvil is ever hidden.
- Each rock dithers out on its own: fade start = 900 + 10 m per metre of drawn size (cleat 925 m, table 955 m), band 60 + 15 m per metre, capped at 1,600 m.
  - The shader measures from MODEL_MATRIX[3], the instance's own spot. Godot's OBJECT_DITHER can't do this on a MultiMesh (checked: it follows the node).
  - Past the fade end, the vertices collapse to a point, so no pixels are drawn. The triangles are still sent, and the table counts them.

## Files
- `ROCKCELL_rockcell_v70_on_v3_M7_ADD1_N2.diff` adds fps/v70/rockcell/rockcell.gd, data/v70/rockcell.json and tests/v70rockcell/ri_rockcell.gd, plus 4 hunks in fps/v66/desert/desert_game_node.gd.
  - Base: v3 (84bd005e) + M7 + M7_ADD1, then N2 with `--3way`. `git apply --check` is clean.
  - On a stack with ringvar/ringshape, `_rock_cells_of(src, rows, rv)`: keep `var small := rv or ...` and add `mode70` / `fade70` under it, as done in the FF2 count tree.
- `ROCKCELL_TABLE.md`:
  - per-view draws and triangles for TODAY / N2 / C512 / C1024 on 5 rock sets (today, F4, RS, F3, ALL);
  - (a) palette K=5/K=4 rows;
  - (b) far-shape rows;
  - the pop proxy.
- `PC_ROW_rockcell.md`: the PC row spec (draws ≤600, frame time inside the hold, pop meter vs N2, look check, gauge).
- `gauge.txt`: gauge PASS, red FAIL, run in the full tree on lavapipe. `out/`: raw JSON and logs per arm, plus shadow stills (`shadow_red_lightcam.png`, `shadow_fixed.png`). `tool/`: count runner, table scripts, palette builder, pal5/pal4.

## (a) Per-pocket shape palette
- With K=5 kinds per pocket (the pocket's top 5, others swapped to the nearest size), candidate 1 drops from 282 to **195** draws and N2 from 416 to 313. Triangles barely move.
- With K=4: 186 and 272.
- This is a look change, so it is the terrain owner's call. The ringshape pieces would follow it.

## (b) Far low-tri shape past 600 m
- Candidate 1 has up to 2,020 big pieces (longest side 8 m or more) past 600 m in view, with 4.4 M LOD0 triangles (measured).
- A 300-tri far shape would save ~3.8 M triangles for at most +161 draws, with no shadow (estimated).
- If the real GLBs import with mesh LODs, Godot already cuts some of this. Stand-ins have no LODs. PC check.

## Pop
- N2 fades about 5 rocks per cell node together, by the cell's distance.
- Candidates 1 and 2 fade one rock at a time, each by its own distance, over a 60 m or wider band starting at 925 m or more (N2's nearest edge is 900 m).
- So pop should be no worse than N2. That is reasoning, not a measurement: the PC pop-meter row decides.

## Not done here
PC frame time, the pop meter and the look check (PC_ROW_rockcell.md). Counts are from the FF2 tree, which was built with the first fade shader; the fix doesn't change draws or submitted triangles.
