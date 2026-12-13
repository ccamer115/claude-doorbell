# CRV17 item 14: FlightRecorder wired to FPS / Survival with tick, build SHA and seed (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: done. In the 3D game every heartbeat line now carries `fps3d[tick=.. build=.. seed=.. mode=.. net=.. clock=.. wave=.. alive=.. players=..]`. The crash JSON gets an `fps3d` block, and the breadcrumb trail gets FPS3D events (start, drop-in state, each wave, run lost). Switch `fps3drec_v70`: data default ON (Claude1 16:56Z). The off switch and red control is `REACH_FPS3DREC_V70=off`.**

## Diagnosis (source read + measured)
- `client/diagnostics/recorder.gd` reads only the 2D sim (`host.view()`, `link.view()`). In the 3D desert game neither is bound, so lines said `tick=0 seed=0` and the crash JSON had no build, seed or game state. Measured with the switch off: `HB ... tick=0 t=0.0 sclock=0.0 seed=0 world=- ...` (logs/RED_fps3drec_off.log).

## Fix (`14_fps3drec_v70.diff`, -p1 on 8d973774; applies together with items 13 and 15)
- New `fps/v70/fps3drec/fps3drec.gd`. One node under the desert game, placed by **1 hook line** at the top of `fps/v66/desert/desert_game_node.gd setup()`, so it runs on every peer (host, joiner, solo). It registers as `FlightRecorder.fps_src` and only reads the game. Events go into the recorder's ring.
- `recorder.gd`: one static var, `_fps3d_field()` appended to the heartbeat line, and an `fps3d` block in `crash_dump()`. With no source (switch off, the 2D app, gauges) the line and dump are byte-identical to before. The old `tests/client/test_recorder.gd` passes 8/8 on the patched file.
- **Build:** `REACH_BUILD_SHA` (set it in the cut's bats), else `res://build_sha.txt` if the cut writes one, else `nosha`. This is always followed by the version id (`version_v58.local_id()`) and the .pck name:size:mtime in the dump. **PC action:** have the cut set `REACH_BUILD_SHA=<main sha>` in PLAY/HOST/JOIN bats (I didn't touch the bats because F1-F4 own them), or write `build_sha.txt` into the pck.
- **Seed:** Godot has no getter for the global RNG seed. With the switch on, the node picks a seed (`REACH_SEED` if set, else `randi()`) and calls `seed()` once at desert setup. `randf()/randi()` then replay with `REACH_SEED=<logged seed>`. Objects with their own `RandomNumberGenerator` are not covered. This is the one behaviour change on the switch, and it does not change the distribution.
- **Gauges and goldens are untouched:** under `--script` the data default does nothing (no node, no reseed). Only an explicit `REACH_FPS3DREC_V70=on` builds it there. So boot_world node counts and the probes that call `seed()` themselves (probe_litkey) do not move.
- **Tick** = physics frames since desert setup. **Wave** = the survival plan's current wave id. **Players** = 1 + NetWorldV67.remotes.

## Checks (logs/, rows_fps3drec.json, runrows.py with sunday_lan PLAY.bat env, headless)
| Row | Result |
|---|---|
| fps3drec_on (`=on`, REACH_SEED=424242) | **PASS** HB tick 422 seed 424242 build nosha/58.0.0+V68-2026-12-10 mode survival; HBTICK 362 -> 422; DUMP fps3d block ok; TRAIL 4 FPS3D crumbs (start, wave 0, dropin wait, dropin play) |
| RED_fps3drec_off (`=off`) | **FAIL (4)** as wanted: line has no fps3d, dump has no block, trail empty |
| script_default_inert (no env, --script) | FAIL (4) as wanted: nothing built under --script by default |
| tests/client/test_recorder.gd | 8/8 passed (patched recorder) |
Parse: 0 errors on all 5 files.

## Not run / limits
- The joiner and LAN host were not run (6-instance LAN is too heavy here). The hook is in desert setup, which joiners also run (read, not proven).
- The windowed game with the recorder autoload armed was not run in the cloud (the autoload is inert under --script, so the gauge makes one by hand). The PC check is to play PLAY.bat for ~10 s, quit, and look at `user://logs/heartbeat.log` for `fps3d[`.
- `wave=0` here = before the first launch. This is a cloud stand-in world (flat ground, no art, no .so).
