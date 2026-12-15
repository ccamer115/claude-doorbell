# N33 fxbuf_v70 (refill 25 O4, Claude2 cloud, 15 Dec 2026)
Switch fxbuf_v70 ON (data/v70/fxbuf.json). PLAY_SAFE: `set "REACH_FXBUF_V70=off"` (bat in this folder, line after SAVEHARD).
- effects.render_frame: each batch writes one PackedFloat32Array (16 floats/instance) and uploads it with ONE multimesh_set_buffer per drawn batch per frame (was set_instance_transform + set_instance_color per particle: up to 2,200 RS calls per batch). Warm-up instance uses the same path.
- b8rest_v58: carrier manifest file_exists asked once per carrier id (was every carrier); live count per kind kept on every append/remove (was a scan of `live` at every bind). All 5 `live` mutations go through _live_put/_live_cut.
- NOT done: survival burst team grid (surv.gd _burst). The burst runs once per bomb impact and blastq_v70 already culls by distance squared first; a team grid would need a per-frame build that costs more than it saves. No grid exists to reuse.
## Checks (cloud)
- Gauge tests/v70fxbuf/g_fxbuf.gd (xvfb + opengl3, real renderer): SAME 600/600 instances identical (transform + colour) on vs off; CALLS 6 uploads for 10 batches; DISK 5 asks for 40 carriers + 1 missing id (refusal kept); LIVE 300 adds/cuts, 0 count mismatches. PASS 4/4.
- Red `-- off`: CALLS FAIL (0 uploads), DISK FAIL (41 asks). FAIL 2.
- tests/v70longrun/g_longrun.gd (b8rest carriers) PASS. tests/v58/test_astra2 fails only its 3 art-swap rows (cloud stand-in GLBs).
- FPS goldens 6/6 identical to 93cf0041 ON dumps. Gates green: swreg, playsafe 259, hdr, dupkeys, growscan (+2 baseline rows with reasons), rmflag, deadfiles, swcopy, godhook, warnscan.
- No timing claim from the cloud. PC row: one firefight frame-time A/B (REACH_FXBUF_V70=off vs on).
## Apply
Diff fxbuf_N33_on_v7b_N10.diff on 8070da40 (v7b + L4 + N10).
