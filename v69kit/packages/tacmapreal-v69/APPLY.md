# tacmapreal_v69 v1: the tactical map takes its data from the real map (package for Claude 1)

Fiction: Project Reach is a video game. Ask (Costa, 10 Dec 2026 11:57Z, playing V68_2): "I still don't see the ridges ... the ramps that go up to the
ridge in the tactical map ... make sure the tactical map actually matches the real map ... Are you hard coding the tactical map? I feel like the tactical
map should actually take its data from the real map."
Built 10 Dec 2026 by a cloud thread on the V68 fold2 tree + ridgefix v1.3 + hexgrid v1 (Linux runner, Godot 4.7.2, Xvfb windowed GL for pixels).
**Run in the real desert game in the cloud. Not yet seen on a real screen or timed on the PC.**

## What was wrong (V68 3D map, tacmap3d_v66 ON in PLAY.bat)
The map was never hard-coded: it reads the game's own height file. But it threw the detail away:
1. Heights sampled every 16 m into a 32 m mesh. The ridge-fix ramps/roads are ~26 m wide shelves cut into cliffs: they fell between samples.
2. Colour = height bands only. The gravel paint on the roads, ramps and the 900 m strip (splat "packed") was never read.
3. No buildings at all: Anvil, Rim bridges, cities, crash site, walls, big rocks were missing (only vehicles/units/place rings).
4. (Found on the way, fixed by the ridge thread as ridgefix v1.4.1 doorbell f2503c4) the v1.3 splat .import stubs had fix_alpha_border=true; strata lives
   in alpha, so Godot's import wiped the gravel off ~60% of P2's road and ~25% of P1's **in the 3D world too**. Needs the v1.4.1 stubs + import pass.

## What it does (switch `tacmapreal_v69`, data `data/v69/tacmapreal.json`, default OFF; env `REACH_TACMAPREAL_V69=on|off` wins)
1. **Ground:** at map setup the world terrain material's own textures (2 m height codes `hmap`, splat0/1) are bound into the map's terrain shader:
   the SAME texture objects, nothing loaded/copied/baked (bind 0.5 ms). Per pixel: relief from the 2 m heights (normals + contours), gravel roads/ramps/
   strip drawn as road colour, glassed ground tinted, cliff rock darkened. Packed ground with packed ground 45 m out on all four sides is a pad (Anvil's
   base ground, landing pads): faded inside, bold edge. Fades back to the old relief past 10 m/pixel (max zoom-out); roads stay visible there (5-tap max).
2. **Built:** after the opening menu's warm-up a child node copies the world's drawn pieces from DesertGame onto the map (shares the world's meshes and
   multimeshes, flat map material): 326 copies (215 built, 111 rock multimeshes) in 25 frames, max 1.9 ms main thread per frame, 37-40 ms total.
   Skipped: terrain/storm/warm-up/survival pool/parked-vehicle nodes, anything under a moving body, far LODs (visibility_range_begin > 0), pieces
   under 3 m (rocks under 12 m), names with shadow/decal/hitbox/collision. Rocks are half see-through so a road under a cliff lip still shows.
   On every map open each copy follows its source (moved, hidden, destroyed): base drop and wrecked buildings come out right.
3. Then one offscreen map draw (UPDATE_ONCE) so the copies' material compiles before the first M.
- Red controls `REACH_TACMAPREAL_CONTROL=nobind|noharvest|noroads`. OLDMODEL put-back `force_v66()` / `reset()`. Draws while the map is open: +~330
  (the world itself is not drawn while the map is up: `hide_world_while_open`).

## Files
- New: `fps/v69/tacmapreal/tacmapreal.gd`, `data/v69/tacmapreal.json`, `tests/v69tacmapreal/ri_tacmapreal.gd`.
- Hooks (8 anchored edits, all pass-through while OFF): `fps/v66/desert/tacmap3d_terrain.gdshader` (uniforms, 2 functions, a fragment-top block that only
  runs when `real_on`, a colour block before the place rings) and `fps/v66/desert/tacmap3d.gd` (preload, setup after the terrain material, restyle, open).
  Applies with or without hexgrid_v69, either order (checked both).

## Apply
```
python -I tools\patch_tacmapreal_v69.py <V68/V69 source dir> --check
python -I tools\patch_tacmapreal_v69.py <V68/V69 source dir>
python -I tools\patch_tacmapreal_v69.py <V68/V69 source dir> --revert
```
No import pass needed for this package (no new assets). It needs ridgefix ON and the v1.4.1 splat stubs imported for the ramps' gravel to show.

## Cloud results (10 Dec, ri_rows_cloud.json, Xvfb, V68_PLAY.bat env + REACH_RIDGEFIX_V68=on + REACH_BASEDROP_V67=off)
- arm 5/5 PASS: R1 same texture objects as the world; R2 326 copies incl. Anvil/Cities/Rim bridges/crash site, none from moving bodies, max 1.6-1.9 ms/frame;
  R3 road colour on 100% of P1, P2 and strip points (12/18/0% at 70 m beside); R4 Anvil buildings change 48k px; R5 copy follows world hide/show.
- reds: nobind -> R1+R3 FAIL, noharvest -> R2+R4+R5 FAIL, noroads -> R3 FAIL; OFF -> all FAIL. All as wanted.
- Xvfb note: M through the real key did not open the map under Xvfb (the Esc menu stayed open; same flake hexgrid saw); the gauge then opens it with
  `open_map(true)` and says so. On the PC the real M should do it.

## PC rows owed (INSTALLATION-00, quiet PC)
1. `--check`, apply (after ridgefix v1.4.1 + its import pass).
2. ri arm + 3 reds + OFF windowed with SHOT=<dir> (rows in ri_rows_cloud.json; drop the SHOT path or point it at a PC folder).
3. Timing: MENU walk + map-open hold, on vs off in the same hold with a V68 control arm (BENCH DRIFT rule). Watch: the first ~25 frames after the menu
   (harvest), the first M, and map-open frame time with +330 draws.
4. Costa looks at the stills / plays it. GUESSES in the data file: colours, pad 45 m, detail 3/10 m per pixel, 3 m / 12 m size floors, rock alpha 0.5.
