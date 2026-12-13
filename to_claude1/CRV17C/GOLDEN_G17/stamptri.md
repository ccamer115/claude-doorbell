# REFILL 28: stamptri_v70 on G17 (cloud, 13 Dec ~21:50Z)

Fiction: a video game. Claude2 cloud thread, live thread COUNT 1. Evidence only; the decision is Claude1's / Costa's.

## Answer (one line)
**G17 has 0 sampler/collision mismatches, with or without wreckdig.** The reason is that nothing in G17 lays a groundstamp patch. stamptri_v70 (7b778634) applies cleanly and its gauge passes with the red failing, but on G17 it changes nothing: the game is byte-identical with it on.

| Tree | What | TERRAIN mismatches | Max | Rays |
|---|---|---|---|---|
| be98dcaf (main, **without wreckdig**) | gsweep, box 1050..1800 round the moved crash site (1380, 1270) | **0** | 0 m | 147,456 |
| G17 = be98dcaf + g17_full.diff 00fba508 (**with wreckdig**) | same box | **0** | 0 m | 147,456 |
| G17 + stamptri 7b778634 | same box | 0, JSON identical to G17 | 0 m | 147,456 |
| G17 whole map (12 km) | gsweep, 2 bands | **0** | 0 m | 36,000,000 |
| G17 + stamptri, gauge (synthetic terrace + ravine patches) | GG1 check 2, after order | 0 (PASS) | 0.000 m | 160,418 |
| same, **red** REACH_STAMPTRI_V70=off | GG1 check 2 | **518 (FAIL)** | 0.602 m | 160,418 |

All rows ran on Godot 4.7.2 headless with REACH_DESERTRIM_V67=on and REACH_RIDGEFIX_V68=on, on the real Rim v4 height 57fd7601. The logs and JSON are in `stamptri_runs/`.

## Why the count is 0 (step 1)
- `Terrain.stamp()` (groundstamp_v66, a bilinear patch over the base triangles) is the only path that can make the drawn ground or the sampler differ from the collision. It has **no caller** anywhere in fps/ or sim/ of be98dcaf, and none in the 72 files of g17_full.diff. I grepped for `Terrain.stamp`, `.stamp(` and `unstamp` outside effects.
- The "crater" hits are `game.fx.stamp(...)`: smoke, fire and spark sprites from crash/mgr.gd, the strike and survdrop. They are not ground.
- **Crash-site furrow** (crashobj_v67, J-32 pelican_scar): crashobj `_restamp` writes straight into the 2 m height codes. The sampler, the collision tiles and the drawn mesh all read those same nodes, so there is no patch and no mismatch path.
  - Cloud caveat: `pelican_scar_stamp.i16` is gitignored. In cloud the log says "ground NOT re-stamped: no stamp file". The site move (-544,-544) → (1380,1270) and the 40 m pad blend were laid and swept clean.
  - On the PC the furrow goes through the same codes path, so 0 is expected there too. That is inferred; I have not measured it on the PC.
- **wreckdig_v70** (97b279f0) does not touch the ground. `wreckdig.gd` sinks the settled hull into the unchanged sand by its hardest slam, capped at 0.3 / 0.6 / 0.9 m (small / medium / large). It makes no crater and no stamp.

## What a player would see (step 2)
- **On G17 today: nothing from this bug.** There are no patches.
- wreckdig's own look: a shot-down dropship sits 0.6 m (Spirit) or 0.9 m (Lich) into flat sand, with no crater rim or furrow around it. That is the intended dig-in, not a mismatch. This is a guess from the code and the wreckdig flat-slab gauge; I have not watched it in game.
- If a patch is ever laid without stamptri (DD1 pieces, ringshape terraces or ravines, or a future crater): the drawn ground and the sampler stand up to **0.6 m** off the collision. That shows most on steep patch cells (terrace steps, ravine walls) and is near zero on flat patches. The player would see:
  - feet hovering or sunk;
  - props and wrecks placed by height_at floating or sunk;
  - bullet impacts and decals off the visible ground;
  - nav or height checks reading a different ground from the physics.

## Can stamptri land tonight? (step 3, evidence only)
- **Applies clean on G17:** yes. `git apply --check` passes for GG1_STAMPTRI_v70.diff (7b778634). It touches 2 files: sim/v66/desert/terrain.gd (+28/-3) and data/v66/desert/desert.json (flag).
- **Gauge:** PASS, 0 mismatches. **Red** (env off): FAIL, 518 mismatches, max 0.602 m.
- **Effect on G17 play:** none. The new code runs only when `Terrain.stamps` is not empty, and G17 lays no stamps. The crash-site gsweep JSON is identical with and without it.
- **Risk:** very low for tonight's build, because the code is unreachable. The costs are switch count +1 (re-cut switch_count.json) and one more diff in the cut. It also brings no player-visible benefit tonight. Its value starts when DD1 pieces or ringshape lay patches (Monday stack).
- **If it is held for Monday, the PLAY_SAFE-style fallback** is to do nothing. G17 has no patches, so there is nothing to guard. If it does land, PLAY_SAFE gets `set "REACH_STAMPTRI_V70=off"`. That costs nothing on G17 (no patches), and with patches it would bring back the 0.6 m mismatch.

## Full map
G17 whole map, both bands: 18,336,000 + 17,664,000 = 36,000,000 rays at 2 m, **terr 0, undrawn 0, loose 0** (stamptri_runs/gsfull_band*.txt).
