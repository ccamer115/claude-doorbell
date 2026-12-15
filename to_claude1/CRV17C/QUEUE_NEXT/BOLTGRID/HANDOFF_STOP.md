# BOLTGRID HANDOFF_STOP (15 Dec 11:22Z, hard stop at 98% usage)
Job: build the two per-tick soldier cell grids (soldier_hits 8 m bolt-ray grid; npc60_perf_v58 4 m near-miss grid) in C++ so the ~924 allocs/tick
and ~221 us/tick rebuild go away, shots/kills identical, switch boltgrid_v70 ON + PLAY_SAFE + gauge + red. Demo-critical: NO (perf nicety; ~0.2 ms/tick cloud).

## State: code written + Linux .so built, NOT run or tested yet
- Tree: cloud /home/user/w/v7d, branch aa4b at cac72d36 (AA4+AA4B). WIP uncommitted on top (nothing half-applied anywhere else; nothing pushed).
- wip/hooks.diff (sha256 01e3b32084f8): soldier_hits.gd (_grid_build/_candidates/_corridor call BoltGridV70 when live) + npc60_perf_v58.gd (near_miss native branch, keyed rebuild).
- wip/new_files.tgz (sha256 0f5d7f8d3ef3): native/reach_grid/{SConstruct,build.sh,src/reach_grid.{h,cpp},src/register_types.cpp}, bin/reach_grid.gdextension,
  bin/reach_grid.linux.template_debug.x86_64.so (godot-cpp c83a6514, api 4.7.2), fps/v70/boltgrid/boltgrid.gd, data/v70/boltgrid.json.
- Apply: on AA4B (v7d + QUEUE_NEXT/AA4B/AA4_plus_AA4B_on_v7d.diff): git apply wip/hooks.diff; tar xzf wip/new_files.tgz.
- Falls back to the GDScript grids when ReachGrid is not loaded (Windows DLL not built), so applying it cannot change a PC run until the DLL exists.

## Next steps (not done)
1. Parse check both .gd; fight A/B des_skirmish --n=200 --secs=60 --seed=1 --fight: must print shots 2831 kills 67 ON and OFF; time + allocs (mcount shim, wrap director.step).
2. Gauge tests/v70boltgrid: ON vs OFF candidate lists equal for random rays (box, corridor, near_miss), red = ReachGrid.set_control(1) (drops every 7th soldier) must FAIL; red 2 env off -> live() false.
3. swreg entry (alphabetical, textual insert), PLAY_SAFE line set "REACH_BOLTGRID_V70=off" (CRLF), regen v70hdr/swdoc/swman/envgate, goldens 6/6 SAME, gates 40/41.
4. OWED: Windows DLL build (laptop/PC: native/reach_grid/build.sh, llvm-mingw), then a PC frame row.
Risk to check: corridor() float steps must match GDScript Vector2 maths exactly (written to, not yet verified by the gauge).
