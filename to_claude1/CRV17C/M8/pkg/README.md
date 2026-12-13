# CRV17C M8 package: drivewall2_v70 (the E1 re-anchor fix), for the cut with E1 (cloud, 13 Dec ~19:10Z)

Result: with the switch on, a refused joiner drive state can no longer carry the vehicle past a wall or under the ground. The gauge HOLDS with it on and is seen CROSSED with it off. A clear re-anchor behaves exactly as before. E1's gauge is 6/6, B2's pair is PASS, and the J9 rejoin pair is below.

## Apply
- `M8_drivewall2_v70_on_v3.diff` (4 files, +178/-1). It applies clean on 8d973774 + I5 v3, and on 8d973774 + main 895bbfae + v3 (checked both).
- Files:
  - New data/v70/drivewall2.json (flag drivewall2_v70 true).
  - New fps/v70/drivewall2/drivewall2.gd (reader + `anchor()`).
  - New gauge tests/v70drivewall/drivewall2.gd.
  - **1 line changed** in fps/v67/vehnet/vehnet.gd `_host_drive`'s refusal block: `var auth = DriveWall2.anchor(v, d.last_ok_pos, v.global_position)`.
- PLAY_SAFE.bat line: `set REACH_DRIVEWALL2_V70=off`. Red: the same env.
- It does nothing when drivewall_v70 is off. With PLAY_SAFE's `REACH_DRIVEWALL_V70=off`, the old path runs exactly.

## What it does
On a refusal, vehnet re-anchors on the host's copy, which the host tick moved up to 200 ms ahead along the last velocity without a sweep. drivewall2 tests the move from the last agreed state to that copy with E1's own WALL/UNDER test (E1's gauge counters are not touched). If it crosses, the re-anchor is the last agreed state. If not, it is the copy, as before. It costs one extra ray, and only on a refusal.

## Gauge tests/v70drivewall/drivewall2.gd
It uses the real `_host_drive`, real packets, and the host tick's extrapolation line run as written. Unlike E1's gauge, the copy is not put back by the gauge.

| row | ON | red REACH_DRIVEWALL2_V70=off |
|---|---|---|
| CROSS (3-packet wall bypass) | HELD: anchor x 9.00, next state refused | **CROSSED: anchor x 17, next state taken, agreed x 18 (FAIL)** |
| UNDERX (copy 7 m under ground) | anchor y 1.00 | **anchor y -7.00 (FAIL)** |
| OPEN (copy clear, refused for speed) | anchor = copy x 8.00 | same |
| SIDE (parallel 0.3 m from the wall) | anchor = copy | same |

Logs:
- logs/gauge_on.log: `DRIVEWALL2 RESULT PASS rows=4`.
- logs/gauge_red_off.log: `FAIL rows=4 CROSS UNDERX`.
- logs/drivewall_off_inert.log: with drivewall_v70 off, drivewall2 is inert, so the CROSS and UNDERX rows fail.

## Other gauges on the tree with M8
- E1 tests/v70drivewall/drivewall.gd: PASS rows=6 (logs/e1_gauge_with_m8.log).
- B2 respawnsync real pair (tests/v70respawnsync/run_pair.sh): `RESPAWNSYNC RESULT PASS`, rc 0 (logs/b2_pair_with_m8.log).
- J9 rejoin pair (tests/v70rejoin/j9_pair.sh, early kill, on v3 + J9 diff + M8): see J9_RESULT.txt.

## PC runner note: bridge-drive row (needed, E1 + M8 on)
The RimBridge_* decks (fps/v67/desertrim/rim_build.gd:67, fps/v66/desert/rim_bridges.gd:18) and RimSpire_* (rim_build.gd:145) are layer 1. E1 skips only `DesTile_*`, and its ray runs 0.5 m above the vehicle origin. A deck lip or abutment step higher than that would refuse a legal drive onto a bridge, and the player would rubber-band.

Row:
1. LAN pair, Rim ON (V68 bats), the joiner drives a Warthog and a Scorpion over each Gash bridge, both directions, at full speed.
2. Afterwards, `findstr /C:"through the world (Rim" host log` must print nothing. Also count `refused a drive state` lines: there should be 0 on a clean drive.
3. If any line prints, the fix is to skip `RimBridge_` in drivewall.gd:77 like the ground tiles. The UNDER test still guards the ground.

## Fail-open beyond 300 m from the host player: acceptable for LAN, in my view
- Rock bodies stream only within 300 m of the HOST player (desert_game_node.gd:575-584). Far from the host, a modified joiner could drive through rocks on the host's copy.
- An honest joiner never does, because their own game streams rocks around themselves and collides with them. The host player is more than 300 m away and barely sees it.
- Buildings, walls, bridges and the ground are not streamed this way, so E1 still guards them everywhere.
- For the Dec LAN test with friends this is acceptable. If wanted later (Monday+), stream rock bodies around joiner-driven vehicles too, the way RemoteWatch keeps hit tiles per joiner.
