# CRV17C F5: chase camera cast_motion every frame (camcast_v70). Fiction: a video game.
Base: main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch: `F5_camcast_v70_on_8d973774.diff` (`git apply` at the repo root). Checked clean on 8d973774 alone AND on 8d973774 + CRV17 00, 12, 3, 5, 6, 8, 9, 13, 14, 15 + CRV17C A2, B2.
Switch **camcast_v70**: env `REACH_CAMCAST_V70=on|off` wins, then `data/v70/camcast.json` = **true** (default ON). PLAY_SAFE.bat: `set "REACH_CAMCAST_V70=off"`.

## Diagnosis (finding CONFIRMED, measured)
`fps/systems/camera_director.gd` tick() (the review's lines 108-136 are tick(), not _process):
- The side-view search (4 sphere cast_motion) sets `avoidance_cooldown` only when it CHANGES side. With the arm short (walls round a parked vehicle) and no side better, it runs **4 casts every tick** for as long as that lasts. Measured: 480 casts in 120 ticks.
- A flown craft on a side orbit runs the ease-back cast every tick until it is back. Measured: 88 casts for an 88-tick ease-back. Worst case is 5 casts + the interior roof ray per tick, as the review says.

## Fix (OFF = old code; the only extra in OFF is a cast counter)
- A search that finds nothing better waits `retry_s` (0.25 s, GUESS) before the next one. The first search when the arm goes short is still immediate, and a successful hop is unchanged (0.8 s cooldown as before).
- The ease-back room check refreshes every `easeback_s` (0.1 s, GUESS). The easing still runs every tick from the last answer, so the same ease-back time was measured.

## Gauge `tests/v70camcast/ri_camcast.gd` (measured: the real director, a stand-in vehicle, real walls, 60 Hz ticks)
| Row | ON | red env=off |
|---|---|---|
| BOXED: walls 2 m on every side, 120 ticks | **28 casts** (arm 2.76 m) | **FAIL 480 casts** |
| OPEN: wall behind, sides open (keep) | hop at tick 1 | hop at tick 1 |
| PLANE: craft on a side orbit (keep + count) | back to 0 at tick 88, **13 casts** | **FAIL**: back at 88, 88 casts |
ON: `CAMCAST RESULT PASS`, exit 0. OFF: `CAMCAST RESULT FAIL BOXED (480 casts), PLANE (back 88, 88 casts)`, exit 1. Logs in `logs/`.
Not measured: the ms saved per frame in the real desert (cast_motion cost depends on the scene; PC timing owed, as with any perf item). Behaviour change: when a side opens while a fruitless wait is running, the hop comes up to 0.25 s later.

## Ready to fold
`git apply`, add `set "REACH_CAMCAST_V70=off"` to PLAY_SAFE.bat, run the gauge green and red.
