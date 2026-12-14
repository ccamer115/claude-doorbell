# PC row spec: ROCK STACK on main 3b73c817 (J-20261214-42). One row, 4 arms. Fiction: a video game.
Build: main 3b73c817 + `J42_ROCKSTACK_rockpal_ON_rockfar_OFF_on_main_3b73c817.diff` (`git apply --check` clean in the cloud). Rim ON (V68 bats). Same pck, same perf_game walk, same soldier count in every arm (the PC's standard count; the cloud used 0). Real art (the cloud used stand-in rocks with the manifest's triangle counts, no LODs).

| arm | env |
|---|---|
| A: N2 (control) | REACH_ROCKCELL_V70=off REACH_ROCKFADE_V70=on REACH_ROCKPAL_V70=off REACH_ROCKFAR_V70=off |
| B: main today (c512) | REACH_ROCKPAL_V70=off REACH_ROCKFAR_V70=off |
| C: shipped default (c512 + K5) | (no env: data) |
| D: c512 + K5 + far | REACH_ROCKFAR_V70=on |

## Rows and pass bars
1. **Rock draws, worst of the 5 FF2 views** (tool/ff2_count.gd + tool/cams.json, or RENDER_INFO with rocks shown minus hidden). Pass: 600 or fewer. Cloud: A 195, B 121, C 101, D 204.
2. **Frame time** p50/p99 over the perf_game walk, pck vs pck. Pass: C no worse than B; D ships ON only if it beats C by more than noise. Reference 1412 pck ~11.1 ms.
3. **Triangles, worst view, with the game's mesh_lod_threshold** (RENDER_INFO primitives). Report only. Cloud (LOD0 upper bound, stand-ins): A 3.32 M, B 4.18 M, C 4.06 M, D 3.35 M. The real rocks have import LODs (generate_lods=true), so the PC number is what decides whether D's far shape saves anything on top of Godot's own LOD.
4. **Pop:** `tests/v70rockcell/pop_run.sh <tree> <out> today` then `pop_compare.py <out> PAL N2 today` and `pop_compare.py <out> COMBO N2 today`: PASS. Red `pop_compare.py <out> TODAY N2 today` FAILS. Cloud: hard pops 0 in all arms (TODAY 2,881); worst step N2 74, C 12, D 12 (+264 far-shape swaps on the S chord, at most 24 in one step, cross-faded over 40 m).
5. **Look check** at 300 m, 1 km and 1.5 km, C vs B: table boulders in the ring now draw as sail boulders (1,267 rocks; taller, narrower); each pocket shows 2-6 shapes. D only: big rocks past ~0.8 km (log line ROCKFAR / FF2FAR says lod or block).
6. **Gauges on the PC:** tests/v70rockpal/ri_rockpal.gd PASS (reds REACH_ROCKPAL_V70=off -> RP-1 FAIL, REACH_ROCKPAL_FIT=off -> RP-5 FAIL); tests/v70rockfar/ri_rockfar.gd PASS (red REACH_ROCKFAR_CONTROL=same -> FR-2 FAIL); tests/v70rockcell/ri_rockcell.gd PASS (red REACH_ROCKCELL_CONTROL=lightcam FAIL).
7. **Nav:** no rebake needed for C: no palette swap grows a rock's footprint by more than 0.5 m per side (RP-5). Swaps that shrink (table -> sail) leave nav blocking a little empty ground. A full K5 swap (16 more rocks, up to 2.5 m bigger) would need a PC rebake: not shipped.
