# CRV17 item 3: reapcap_v70 (dead soldier ids, log_rows cap, CrowdV66.hidden). Fiction: a video game.
**Updated 13 Dec ~18:10Z (Claude1 ruling 16:56Z): default ON.** Switch **reapcap_v70** reads env `REACH_REAPCAP_V70=on|off` first (PLAY_SAFE.bat: `set REACH_REAPCAP_V70=off`), then `data/v70/reapcap.json` flags.reapcap_v70 = **true**. Reader `fps/v70/reapcap/reapcap.gd`. Gauge green = env unset (data default ON); red control = env `=off`. Both re-run after the flip, same results as below. Wherever the text below says "default OFF" or names another switch reader, this line replaces it.
Base: main 8d973774 (b0b31650 + main_from_b0b31650.diff + ac57a0e2_to_8d973774.diff), Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch: `3_reapcap_v70.patch` (`git apply` at the repo root; checked clean on 8d973774). Switch **reapcap_v70**, env `REACH_REAPCAP_V70=on`; default OFF, no data file.

## Diagnosis (read in code)
- `fps/v67/net/world.gd` `ids` (instance id -> net id) gets one entry per soldier the host ever captured and none is ever erased. The reliable DESPAWN loop at the end of `_capture()` already erases `spawned[nid]`, but not `ids`.
- `surv.log_rows` (one line per `say()`) and `crash/mgr.gd` `log_rows` (~25 append sites) are never trimmed.
- `CrowdV66.hidden` (+ `gait`, `home`): a soldier freed while the crowd drew him never reaches `_release()`, so his entries stay.

## Fix (OFF = old code exactly; every hook is `if ReapCapV70.on():`)
- New `fps/v70/reapcap/reapcap.gd` (switch + `trim()` + `prune_crowd()`).
- world.gd: with the switch on, a soldier's net id -> instance id is noted when assigned; when his DESPAWN goes out, his `ids` entry goes. Net ids are still never reused. Anchors are the soldier id assignment and the despawn loop (away from F2's shots_sent/shots_rx lines).
- surv.gd `say()` and mgr.gd `_physics_process`: past 4,000 rows the log is cut to its newest 3,000 in one slice.
- crowd.gd `_process`: every 300 frames, entries whose soldier is freed leave hidden/gait/home.
- Not touched: `order_log` in world.gd (tests read it by index; one row per player order, small). F2 owns shots_sent/shots_rx.

## Gauge `tests/v70reapcap/reapcap.gd` (measured, cloud)
`godot --headless --path . --script res://tests/v70reapcap/reapcap.gd` ; red: `... -- --control=off`
| Check | ON (PASS) | red control (env =off) (FAIL, as wanted) |
|---|---|---|
| IDS: 20 waves x 50 soldiers, host `_capture()`, all freed | ids 0 | ids 1000 |
| LOGS survival (6,001 rows) | 3,999 | 6,001 |
| LOGS crash (6,000 rows + one tick) | 3,000 | 6,000 |
| CROWD: 200 freed + 1 live in hidden, 302 frames | hidden 1, gait 0, home 0 | hidden 201, gait 200, home 200 |
ON: `REAPCAP RESULT PASS`, exit 0. OFF: `REAPCAP RESULT FAIL IDS (1000 left), LOGS survival (6001 rows), LOGS crash (6000 rows), CROWD (201 hidden)`, exit 1. Lines in `gauge_on_lines.txt` / `red_off_lines.txt`.
Stand-ins: stub game/session/soldier objects (no art, no native .so, no network). The survival row adds rows directly and checks the `say()` hook is present, plus one real `say()` (6,000 printed lines would flood the log).
Not measured: a real 3 h memory plateau (needs the PC soak).
