# hexgrid_v69 v1: build hexes on the map (package for Claude 1)

Fiction: Project Reach is a video game. Ask (Costa, 10 Dec 2026 00:58Z, playing V68): "I would love to have the hexes drawn on the map. You had them at one
point, but I think only when I zoom into a certain level that it would make sense. Or if I'm trying to build something, they automatically pop up."
Built 10 Dec 2026 by a cloud thread on the V68 fold2 tree (Linux runner cache = `Experiments\x_v68fold2_2026-12-07\source`).
**Run in the cloud, in the real desert game (V68_PLAY.bat switches, headless Godot 4.7.2, real input). Not yet seen on a real screen or timed.**

## What "had them at one point" was
No in-game hex overlay ever shipped. The hexes Costa saw were the 28 Nov tactical-map mockup (`tacmap/src_tail.js`, hex rings round each base) and
the 1 Dec map-model renders (`tacmap-models/scene.js`, hex grid + filled build footprints). Same grid used here: Firebase Anvil's 36 m flat-top grid
(`data/v66/desert/anvil_layout.json` "grid", edge 18 m, hex (0,0) on pois.firebase_anvil).

## What it does (switch `hexgrid_v69`, data `data/v69/hexgrid.json`, default OFF; env `REACH_HEXGRID_V69=on|off` wins)
1. **Map:** the 3D tactical map's terrain shader draws thin hex lines (cyan on style A, dark brown on style C). They're faded in by camera distance:
   none past 1,800 m, full under 1,200 m (GUESS). The map opens at 3,200 m, so it opens clean and the hexes come up as you zoom in. Hexes smaller than
   ~14-26 px on screen also fade (the far side of a tilted view). No extra draw call; one uniform.
2. **Build:** while the requisition menu is open (the buy menu, key U), thin hex ribbons lie on the ground round the player (6 rings, 127 hexes, out to
   ~190 m, fading at 120-180 m). The 4 empty big-gun hexes are amber and twice as wide. 0.25 s fade in/out. One draw while shown, nothing when hidden.
   Rebuilt only when the player moves 2+ hexes.
- Red controls: `REACH_HEXGRID_CONTROL=always` (map hexes at every zoom) | `nomap` | `nobuild`. OLDMODEL put-back: `force_v66()` / `reset()`.

## Files
- New: `fps/v69/hexgrid/hexgrid.gd`, `data/v69/hexgrid.json`, `tests/v69hexgrid/hexgrid.gd` (logic), `tests/v69hexgrid/ri_hexgrid.gd` (real game).
- Hooks (6 anchored edits, all pass-through while OFF): `fps/v66/desert/tacmap3d_terrain.gdshader` (3 uniforms; one block that runs only when hex_a > 0),
  `fps/v66/desert/tacmap3d.gd` (preload, map_setup after the terrain material, map_tick after _place_cam), `fps/v66/desert/desert_game_node.gd` (attach before the WallLine block).

## Apply
```
python -I tools\patch_hexgrid_v69.py <V68 source dir> --check
python -I tools\patch_hexgrid_v69.py <V68 source dir>
python -I tools\patch_hexgrid_v69.py <V68 source dir> --revert
```

## Cloud results (10 Dec, V68 fold2 tree)
- Patch: all 6 anchors found once; applies clean.
- Logic gauge `tests/v69hexgrid/hexgrid.gd` (REACH_HEXGRID_V69=on): **5/5 PASS** (grid matches the layout's reserved hexes to 0.000 m; 400/400
  round-trips; map gate 0 at 3,200 m, 1 at 600 and 60 m; the patched shader compiles with the uniforms; ground mesh 127 hexes, height error 0.000 m,
  shows in 0.23 s, hides in 0.23 s; OFF put-back makes nothing). Reds: always -> G2/G3 FAIL, nomap -> G2/G3 FAIL, nobuild -> G4 FAIL.
- Real game `tests/v69hexgrid/ri_hexgrid.gd` + V68_PLAY.bat: arm **3/3 PASS** (M opens at 3,200 m with hex_a 0; wheel in to 537 m -> 0.55; out to
  2,560-3,200 m -> 0; U opens the menu -> 127 ground hexes shown at once, hidden 0.15 s after closing). Reds always / nomap / nobuild and the OFF arm all FAIL.

## PC rows owed (INSTALLATION-00, quiet PC)
1. `--check`, apply, import pass.
2. ri_hexgrid arm + 3 reds + OFF on PLAY.bat env (rows in `ri_rows_cloud.json`; windowed, SHOT=<dir> for 3 stills: map open, zoomed in, buy menu).
3. Timing: MENU walk + map-open hold, hexgrid on vs off in the same hold with a V68 control arm (BENCH DRIFT rule). Expect ~0: the map block is one
   uniform branch; the ground mesh is ~10k verts, drawn only while the buy menu is open.
4. Costa looks at the stills / plays it: line weight, colour, the 1,200/1,800 m zoom numbers and the 6-ring ground size are all GUESSES in the data file.
