# FLYINFOG: Costa G21b fly-in fog at 5 km and "Minecraft chunks" pop-in (Claude2 cloud, 15 Dec ~03:40Z)
Costa 01:59Z: "I'm like 5 kilometers out and I can't see anything. Like, it's completely fogged." / "when I got in, it was loading like Minecraft chunks in like little bits."

## Diagnosis (measured in the cloud rig unless marked)
Rig: tests/v70flyinfog/stills.gd, film.gd and g_flyinfog.gd. It uses the game's own terrain_view.gd and ground shaders, plus the DESLIGHT light and fog (deslight.gd apply()).
- Desert heights were baked with tools/desert/gen_height.py --rim4. The Astra study tile was skipped (not in the cloud). Material textures are stand-ins.
- Firebase Anvil is drawn as stand-in boxes at the 10 building spots from anvil_layout.json.
- Rendered with Xvfb + llvmpipe GL.

1. **Fog: this is the cause.** DESLIGHT density is 0.00042, which is 88% fog at 5 km (the map's old value was 0.00018).
   - Base contrast (boxes drawn vs hidden, top 1% pixel difference) at 5 km out / 4,105 m up: 0.041. At 10 km: 0.007. From the 15.6 km start: 0.000.
2. **Storm: ruled out by the PC log.** The wall arrives at 13:00.
3. **Streaming: there is none.** All 1,024 ground chunk meshes are built at load (terrain_view.gd).
   - The "chunks" are detail swaps: the 64 m tile becomes 32/16/8/4/2 m chunks at fixed distances, and every near tile swaps at once at 2,500 m up.
   - Each swap moves heights at once. On a 5 km approach (1,500 m to 300 m up, 160 m/s) there were 14 visible swaps (over 200 px changed), the worst 14,056 px, even under the old fog.
4. **Start distance: explained, not a bug.** flyinfar_v70 (G19, Costa "maybe twice the distance") replaces flyin.json start_dist_m 9000 with g19fix.json far_dist_m 15600.
   - The start (x/z about ±11 km) is outside the drawn ground, which ends at ±8.2 km. The old fog hid the empty edge.
   - flyin.json is not touched here. The stall thread's FLYINALT owns start_alt.

## Fix: flyinfog_v70, default ON (data/v70/flyinfog.json); PLAY_SAFE `set "REACH_FLYINFOG_V70=off"`
1. **Air fog** (fps/v70/flyinfog/flyinfog.gd, called from terrain_view _process):
   - The ground keeps DESLIGHT's 0.00042. With the camera high, fog thins to air_density 0.00012, eased from agl_lo_m 150 to agl_hi_m 1500.
   - A fog thicker than DESLIGHT's (a storm) is never touched.
2. **Outer ring:** one coarse mesh (512 m cells, 1 draw, ~49k triangles, no shadows) carries the ground from ±8.2 km out to ±41 km. Its height eases to the far edge's median over 6 km (new far_h uniforms).
3. **Ground morph** in terrain.gdshader and terrain_skin.gdshader (identical vertex stages):
   - Each vertex slides onto each coarser grid in turn as the distance passes that level's swap (morph_lo 0.7 to morph_hi 0.85 of it), measured from where the vertex is now. A swap therefore changes nothing on screen; normals follow.
   - The tile swap uses the chunks' height-weighted distance at tile_near_m 3,800 (was 2,600 and only under 2,500 m up).
   - The swap check runs every 38 m of travel (update_frac 0.1 × 380 m); the camera height is sent every frame.

## Checks
- **Gauge** tests/v70flyinfog/g_flyinfog.gd (needs a renderer; cloud: xvfb-run ... --rendering-driver opengl3): **PASS 4/4**.
  - GROUNDFOG: 0.00042 on the ground, 0.00012 at 4 km up.
  - SEE5KM: contrast 0.178 against a 0.10 bar.
  - EDGE: 0% empty background from the 15.6 km start.
  - POPS: 0 of 123 checks, worst 176 px. The chunk draws peak at 394 (old 259).
- **Reds:**
  - --control=off: SEE5KM 0.041 and POPS 14 FAIL.
  - nomorph: POPS 14 FAIL (worst 14,056 px).
  - noring: EDGE 24.2% FAIL.
  - Logs are in logs/gauge_*.txt.
- **Gates GREEN** on 11273cdc+v6+loadfinish v2+wavebudget ON: swreg, playsafe 220/0/0, dupkeys, hdr, swdoc, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, warnscan (0 new, 0 parse errors).
- **Stills:** stills/ (before_/after_ at 15.6 km/6,841 m, 10 km/4,105 m, 5 km at 4,105/2,500/1,200 m, 3 km/800 m, 1.5 km/400 m) with NUMBERS.txt, plus FLYINFOG_sheet_before_after.jpg.
- **Film:** FLYINFOG_approach_before_after.mp4 (59 s, 7 MB, real speed): the last 5 km at 160 m/s, before then after.

## Files
- flyinfog_v70_on_11273cdc_v6_lf_wb.diff (11 files, +742/-7). It applies on 11273cdc+v6 + loadfinish v2 + wavebudget ON. On plain v6, only swreg.json and docs/v70_switches.md conflict: re-seed with swreg and run swdoc write.
- PLAY_SAFE_11273cdc_v6_plus_lf_wb_flyinfog.bat.
- FLYINFOG_AB.ps1/.bat: PC row C22.

## PC row C22 (Tue 15 Dec 2026): FLYINFOG_AB.bat -Godot <console exe>
The real fly-in, windowed (ri_flyin row high, 30 s), ON vs OFF ABAB.
- PASS: ON p95 <= 16.7 ms, ON median <= OFF + 5%, ON draws <= 1,000, static memory <= OFF + 64 MB.
- Cost drivers: the ring (+1 draw); more chunk draws out to 3.8 km; the vertex morph (a few extra texel reads per vertex).
- Knobs if it costs: tile_near_m, ring_cell_m.

## Known / for Costa's eye on the PC
- With less fog, two old texture boundaries show from high up as faint straight lines: the painted-map edge at ±6 km and the far-field edge at ±8.2 km. Cloud textures are stand-ins, so judge this on the PC.
- The air fog value is my pick. One number tunes it: air_density, where higher means more haze.
