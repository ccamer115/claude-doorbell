# OFF rows visrange_v68 + shadowcut_v68 (V68 PERF B2/B3): ON in data (2026-12-14T15:42:51Z, cloud, base PC main fec5a422)
One data file, one diff for both: perf68_shadowcut_visrange_ON_on_fec5a422.diff (sha 9b65fdc0..., 2 files, git apply --check clean).

## What ON does (fps/v68/perf68/perf68_node.gd, attached by the desert game host only)
- visrange_v68 (once at attach): every desert dressing piece (cities, rim bridges/spires, oases/wrecks, crash site, parked-lot merge; NOT vehicles, craft, soldiers, terrain tiles) with no draw range gets end = clamp(size x 40, 250, 2000) m; a piece with its own range keeps the nearer one. No fade.
- shadowcut_v68 (every frame, sliced): dressing and vehicle parts further than 60 m from the camera cast no shadow; back on inside 55 m. The player's own vehicle keeps its shadow (seatshadow_v70, already ON).
- Values are GUESS (unratified) numbers from data/v68/perf68.json values.

## Checks (cloud, new gauge tests/v68perf68/g_perf68.gd, stand-ins, reads the shipped data)
- ON: PERF68 PASS 8/8: VIS-SMALL 250, VIS-BIG 800, VIS-KEEP 120, VIS-VEH 0, CUT-FAR off, CUT-NEAR on, CUT-VEH off, CUT-BACK on. g_perf68_on.log
- RED REACH_SHADOWCUT_V68=off: CUT-FAR + CUT-VEH FAIL. RED REACH_VISRANGE_V68=off: VIS-SMALL + VIS-BIG FAIL. red_*_off.log
- tests/v70seatshadow/seatshadow.gd unaffected (forces its own flags).

## PLAY_SAFE (sent to the 6f thread)
set "REACH_SHADOWCUT_V68=off"
set "REACH_VISRANGE_V68=off"

## Deciding PC row (owed; these are perf + look)
- perf_game pck walk ON vs off: frame ms and draw calls (Rule 11). No gain = turn back with the row logged.
- Look check by Costa's eye on the desert: a 60 m shadow cut and 250 m minimum dressing range are GUESS numbers and can show as shadows/props popping on long desert sightlines. If it pops, raise shadow_cut_m / vis_min_m in data (no code change) before turning anything off.
