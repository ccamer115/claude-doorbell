# CRV17C J9: rejoin x3 on a real 2-process pair. One real bug found and fixed (tokenkick_v70). (Claude2, cloud, 13 Dec 2026 ~18:20Z)
Fiction: a video game. Godot 4.7.2 Linux headless, host + headless joiner on 127.0.0.1 with the shipped SURVIVAL_JOIN.bat env. Tree: 8d973774 + I5 v3, the whole stack ON.

## Result
| Row (3 SIGKILLs of the joiner mid-stream, then a 4th join that stays) | Before (v3) | With J9 (tokenkick_v70 ON) |
|---|---|---|
| **IN-PLAY kill** (killed ~90 s after its first snapshot) | **PASS**: each drop seen within ~30 s (ENet's play timeout), each rejoin 10-12 s later gets **net id 2 back** (its own body), name "Friend", nothing left held (j9c) | not needed (same path) |
| **EARLY kill** (killed 6 s after its first snapshot, i.e. inside the first minute) | **FAIL**: the dead link stays in the roster for **120 s** (the NETSTALL load-time timeout is only narrowed to 5-30 s once the joiner is "in play", 60 s after start). The rejoin gets **"Friend 2", a NEW body** (net ids 3, 4, 5); the real body stands in the world until the ghost link times out and its 30 s hold expires, and then it is deleted (j9a, j9b, red j9e) | **PASS**: the new HELLO's machine token matches the old link, which has been silent for 17-24 s, so the old link is dropped at once. All 4 joins get **net id 2**, the name is "Friend", and at the end there is 1 remote, nothing held, roster 2 (j9f; j9d same) |
| ALIVE: host snapshots kept flowing through every drop | PASS (all runs) | PASS |
| Leaks after the last join | none after the ghosts time out (j9b: held empties at grace) | none |

Player impact of the bug: on the LAN night, a joiner whose game crashes or is closed in the first minute and comes straight back loses their body (hp, place) and name ("Friend 2"), and a frozen copy stands there for up to 2.5 min. "Stuck seat" was not covered (the joiner was on foot); a seated drop goes through vehnet.release_peer in the same `_on_peer_left`, which this fix now reaches sooner.

## Fix (`J9_tokenkick_v70_on_v3.diff`, small diff on top of I5 v3, applies alone; main 895bbfae does not touch session.gd)
- `fps/v67/net/session.gd`: notes the time of each link's last packet (a dict write). In T_HELLO, with heldtoken_v70 and tokenkick_v70 on and a non-empty token, `_kick_stale_twin()` runs: a roster peer with the SAME token that has sent nothing for `tokenkick_silent_ms` (3,000 ms) is disconnected and run through the normal `_on_peer_disconnected` (roster out, peer_left, so world holds the body for that token). Then the existing name and held-body rules give the new link its name and body back.
- Two live copies on one machine share the token file, but both send inputs every tick, so neither is ever silent and neither is kicked. This is argued from the code, not run.
- `data/v70/tokenkick.json` flags.tokenkick_v70 **true**; reader `fps/v70/tokenkick/tokenkick.gd`; **env REACH_TOKENKICK_V70=off = old behaviour = the red**. PLAY_SAFE.bat line: `set REACH_TOKENKICK_V70=off`.
- Off: no kick, so the code path is exactly v3 (only the last-packet time is recorded).

## Gauge (real pair): `tests/v70rejoin/j9_pair.sh <label> <port> [KEY=VAL]` with GODOT=...; `KILL_S` sets the kill delay (6 = early, 90 = in play)
Host verdict line `J9H RESULT PASS|FAIL`: every rejoin gets the first body's net id, the player keeps their name, then 1 remote, nothing held, roster 2, and snapshots never stalled.
- ON early (j9f): **PASS**, rc 0. RED `REACH_TOKENKICK_V70=off` early (j9e): **FAIL** (rejoins got net ids 3/4/5, named 'Friend 4'), rc 1.
- The in-play row (j9c) and the first early rows (j9a/b/d) ran with a first gauge version that also wanted 1 proxy_dir body, but the desert pair keeps none there. Their verdict lines say "leak ... proxies 0" only; the body/name/held checks in their logs are as in the table. Fixed in the gauge.
- Each pair run takes about 2-6 min in the cloud. The SCRIPT ERROR lines in the host logs are the cloud's missing rifle art (rifle.gd:95/297), the same in every run.
Logs: logs/<label>_host_lines.txt (J9H, NETSTALL, NETREJOIN, NET host lines) and the runner outputs.
