# Q28 n50 DONE: dbmissilefx_v70 ON, Drawbridge (and every vulguns) missile gets a smoke trail + streak (16:09Z 14 Dec, cloud). Fiction: a video game. Nothing pushed.
Costa's G19 n50: "The missiles that came out of the Drawbridge weren't great; they weren't actually fleshed out."

## Cause (PC g19fix_02 E, re-read on fec5a422)
vulguns.gd _missile_model = body + nose + one small additive cone + a 1.6 / 6 m light, no smoke, no particles. At 260 m/s it is invisible past ~100 m
(still: NOW column is empty sand 0.7 s after launch). Same model serves the Drawbridge roof pair (flightctl db_tick), Trebuchet bay rounds and Vulture drums.

## Fix (switch dbmissilefx_v70, default ON)
- The game's other missile look (vehsweep missiles.gd): hot shader exhaust cone, light 2.0 / 12 m, camera-facing puff smoke trail (120 puffs / 2 s).
- Plus a smoke streak: camera-facing ribbon along the flight path, up to 60 m behind, widening and fading to the tail; it reads from directly
  behind the shooter (projectile rule). On impact, puffs and streak stay in the world and fade (1.2-2.2 s), then free themselves.
- Speed, damage, splash, timing unchanged. n51 ("Trebuchet missiles very weak") is a balance call for Costa, NOT done here. Astra art gap stays open.
- Files (DBMISSILEFX_on_fec5a422.diff, sha256 dae2c5f1..., 6 files): new fps/v70/dbmissilefx/dbmissilefx.gd, data/v70/dbmissilefx.json,
  3 hook lines in fps/v66/vulghost/vulguns.gd (dress after _missile_model; leave_trail before a landed missile is freed; warm_nodes +3),
  swreg entry, gauge + still script. Apply: git apply on fec5a422 (checked in a clean worktree of 59058ca9).

## Checks (cloud, Godot 4.7.2 headless)
- Gauge tests/v70dbmissilefx/g_dbmissilefx.gd (real vulguns.net_ghost path + real Runner): ON PASS 5/5 (MODEL, TRAIL, FADE, WARM, WIRE).
- RED REACH_DBMISSILEFX_V70=off: FAIL 4 rows (MODEL light 1.6 / 6 m no trail, TRAIL, FADE, WARM 5 vs 8).
- golden boot_world ON vs off: byte-identical (cmp).
- Still n50_missile_now_vs_new.png (lavapipe, plain sand scene, side + behind-shooter, 0.7 s after launch). Look numbers are Claude's; Costa tunes.
- Cost (guess, not measured): +1 particle emitter + 2 meshes + 1 light per live missile; Drawbridge fires a pair every 2 s, so <= ~6 live.
- Not run in cloud: the real Drawbridge in the desert (PC row owed: fire RMB pairs, look from cockpit and chase cam).

## PLAY_SAFE
set "REACH_DBMISSILEFX_V70=off"
