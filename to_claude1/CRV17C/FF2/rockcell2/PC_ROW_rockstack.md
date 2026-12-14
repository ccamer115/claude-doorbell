# PC row spec: ROCK STACK, one row, 3 arms (REFILL 32). Fiction: a video game.
Build: v3 + M7 + M7_ADD1 + N2 (`--3way` after M7), then `ROCKSTACK_ALL_rockcell_rockpal_rockfar_on_v3_M7_ADD1_N2.diff`. On the ring stack, apply ringshape/ringvar/ringstrip/ringtor first; see README "Stack apply". Rim ON (V68 bats). Same pck for all arms.

| arm | env (data flags all false) |
|---|---|
| A: N2 (control) | REACH_ROCKFADE_V70=on REACH_ROCKCELL_V70=off REACH_ROCKPAL_V70=off REACH_ROCKFAR_V70=off |
| B: cand 1 | REACH_ROCKCELL_V70=c512 REACH_ROCKPAL_V70=off REACH_ROCKFAR_V70=off |
| C: cand 1 + K5 + far | REACH_ROCKCELL_V70=c512 REACH_ROCKPAL_V70=on REACH_ROCKFAR_V70=on |
Ring switches ON in all three arms (ringshape, ringvar, ringstrip, ringtor, F4 v33), so the row tests the ALL set. Same 5 FF2 cameras (tool/cams.json), same soldier count in every arm (the PC's standard perf_game count; the cloud used 0).

## Rows and pass bar
1. **Rock draws, worst view** (visible + shadow; RENDER_INFO draw calls with rocks minus with rocks hidden, or FF2 ff2_count.gd). Pass: 600 or fewer. Cloud: A 416, B 281, C 339.
2. **Frame time** p50/p99 over the perf_game walk, pck vs pck. Pass: inside the hold (reference 1412 pck ~11.1 ms); C no worse than A by more than the hold.
3. **Triangles** worst view (RENDER_INFO primitives), report only. Cloud LOD0: A 6.50 M, B 10.11 M, C 6.21 M.
4. **Pop:** run `tests/v70rockcell/pop_run.sh <tree> <out> ALL`, then `pop_compare.py <out> COMBO N2 ALL` and `pop_compare.py <out> C512 N2 ALL`. Pass: PASS. The red is `pop_compare.py <out> TODAY N2 ALL`, which must FAIL. Cloud: hard pops 0/0/0 (today 5,137); worst appear/vanish step A 76, B 12, C 12. Report C's far-shape swaps beside it (cloud worst 149 rocks in one step on the S chord, cross-faded over 40 m).
5. **Look check** at 300 m, 1 km and 1.5 km, C against A:
   - the palette (each pocket shows 5 shapes);
   - the far shape at 0.8-1.2 km (log line `ROCKFAR` / RockFarV70.log_rows says whether each kind got its own simplified LOD or the block);
   - rock shadows near the player.
6. **Gauges on the PC renderer:**
   - tests/v70rockcell/ri_rockcell.gd PASS; red `REACH_ROCKCELL_CONTROL=lightcam` FAILS.
   - tests/v70rockfar/ri_rockfar.gd PASS; red `REACH_ROCKFAR_CONTROL=same` FAILS.
   - tests/v70rockpal/ri_rockpal.gd (headless) PASS; red `REACH_ROCKPAL_V70=off` FAILS.
7. **Before any ON:** a nav rebake. The palette changes rock shapes and bodies, and nav is baked from props.json.
