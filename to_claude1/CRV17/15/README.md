# CRV17 item 15: V67 cutscene path kinematic sweep (flyhitch method) (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: the V67 drop-in cutscene's first play step went from 127,019 broadphase pairs to 70, and its frame from ~135-173 ms to ~43-46 ms (cloud CPU). Switch `cutsync_v70`: data default ON (Claude1 16:56Z). The off switch and red control is `REACH_CUTSYNC_V70=off`.**

## Diagnosis (measured)
- ri_flyin `--row=off` (REACH_FLYIN_V69=off: `fps/v67/dropin/dropin.gd` plays, as in PLAY_SAFE) with FLYHITCH's pair watcher gives 127,019 pairs on the first play step on 8d973774 (+ flyhitch, which only acts in the fly-in path). That is the same number FLYIN_HITCH saw.
- Cause (as FLYIN_HITCH found): kinematic bodies moved while the physics server was off. Here those are 32 parked survival craft and their CraftProxyV66 bodies, whose server place is still (0,0,0) while their node is at a pool slot km away. They get swept on the first step. The cutscene also teleports the Drawbridge pad -> route start (1,707 m), the body -> hold spot -> spawn, and the craft -> back home on skip.

## Fix (`15_cutsync_v70.diff`, -p1; applies on 8d973774 with or without flyhitch)
- New `fps/v70/cutsync/cutsync.gd`. `resync(game)` runs once in `dropin._begin()` (the first play tick, before that physics step): every kinematic body more than 20 m from its server place is set STATIC, placed, then set back to KINEMATIC, so there is no sweep. `place(b, xf)` uses the same method for long jumps (> 20 m) of a body and its kinematic children. Short moves stay plain assignments, so per-tick flight is unchanged.
- `dropin.gd`: 4 hook sites (`_begin` resync, `_fly` craft move, `_park_craft`, `_place_body`). Each is `if CutSync.on(): ... else: <original line>`, so off = V67 exactly.
- `data/v67/dropin.json`: `"cutsync_v70": true`. The diff does not touch flyin.gd, net.json, world.gd or the bats.
- Gauge `tests/v70cuthitch/ri_cuthitch.gd` (extends FLYHITCH's `tests/v70flyhitch/ri_flyhitch.gd`, so flyhitch must be in the tree, as it is on the PC). It runs `--row=off`, lets the cutscene play 4 s, skips it (craft home, body to spawn) and reads 30 more steps. PASS = base row OK and pairs <= 5,000 on the first 3 play frames and on every later frame.

## Checks (logs/, rows_cuthitch.json, runner = G16 pack runrows.py, base env = sunday_lan PLAY.bat, `--fixed-fps 60`)
| Row | Result |
|---|---|
| cuthitch_on (data default) | **PASS** first 3 frames max 70 pairs, later max 70, first frames ms [42.5, 18.5, 18.5]; 32 parked bodies placed |
| RED_cuthitch_off (`REACH_CUTSYNC_V70=off`) | **FAIL** as wanted: 127,019 pairs, first frames ms [147.5, 17.9, 13.5] |
| flyin_off_on (ri_flyin --row=off) | PASS (old cutscene node, no seat taken) |
| flyhitch_start_on (fly-in path, unaffected) | PASS 154 pairs |
Repeat run: on 70 pairs [46.1, 15.2, 18.1] ms; red 127,019 [173.4, 31.0, 24.1] ms.

## Notes / not run
- ms are this cloud CPU, headless (no render/shader cost). Pair counts are engine counts and should match on the PC.
- The resync itself costs about 30 ms on the first cutscene tick (the cutscene's tick max was 43.7 ms on vs 14.5 ms off). It is still net ~100 ms faster on that frame.
- Cloud stand-ins: flat ground, no native .so, stand-in Anvil GLBs from item 13 (not in the diff). Goldens were not run: the patch only acts at cutscene start, during the cutscene and at hand-over, with flyin_v69 off.
