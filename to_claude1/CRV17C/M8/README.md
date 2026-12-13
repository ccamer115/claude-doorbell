# CRV17C M8: independent review of E1 drivewall_v70 (cloud, 13 Dec ~18:50Z)

I did not write E1 (the CRV17B 2 thread did) and had not read K7's E1 notes before reading the code. Code: 8d973774 + main 895bbfae + I5 v3. Line numbers are in that tree.

**Verdict:** there is one real hole. The wall check can be beaten in 3 packets, through the refusal path it feeds, and honest players can be sent through a wall the same way. A small fix is measured below. Everything else is minor or a PC check. Nothing blocks the cut, because the switch only adds refusals.

## 1. The refusal re-anchor carries a vehicle through the wall (CONFIRMED, measured)
- **Where:**
  - fps/v67/vehnet/vehnet.gd:409-410: the host tick places a joiner-driven copy at `d.pos + d.vel x age`, with age up to extrap_ms 200, by setting global_transform directly with no sweep.
  - :937 `var auth = v.global_position` and :942 `d.last_ok_pos = auth`: every refusal, E1's WALL/UNDER included, re-anchors on that extrapolated copy. The correction sends the joiner there, and the next state is judged from there.
- **Bypass, 3 packets:**
  1. Send an accepted state 0.8 m before the wall with a legal velocity of 40 m/s toward it.
  2. Send nothing for 0.2 s. The host copy is now at x 17, past the wall (9.8 to 10.2).
  3. Send any state that gets refused. The host re-anchors at x 17, and the next state there is accepted.
  - Probe result: `M8PROBE RESULT CROSSED`, host's agreed x 18.00 (logs/probe_as_built.log).
- **Honest case:** a Warthog driving fast at a wall gets refused for any reason within 200 ms of its last state (lag, a speed spike, or E1 itself). It is snapped to the extrapolated spot, which may be inside or past the wall.
- **Suggested fix** (M8_suggested_fix_reanchor.diff, 2 lines, inside the existing refusal block): if `DriveWall.check(last_ok_pos, auth)` refuses, re-anchor at `last_ok_pos` instead.
  - Probe with the fix: `HELD`, the host stays at x 9.00 (logs/probe_with_suggested_fix.log).
  - E1's own gauge still passes 6/6.
  - It is not packaged as a switch. That is for whoever takes this to decide (it fits under drivewall_v70).
- **Why E1's gauge can't see it:**
  - tests/v70drivewall/drivewall.gd:63 puts the copy back at the anchor after a refusal ("stays where it last agreed"), which the real host does not do.
  - :54 always sends velocity (0,0,5), parallel to the wall.
  - Probe: M8_probe_reanchor.diff (test file only; a copy of E1's harness plus the real extrapolation line).

## 2. Drivable layer-1 bridge decks are not skipped like ground (open, PC check)
- RimBridge_* (fps/v67/desertrim/rim_build.gd:67, fps/v66/desert/rim_bridges.gd:18) and RimSpire_* (:145) are layer 1.
- drivewall.gd:77 skips only `DesTile_*`.
- The WALL ray runs at origin + 0.5 m (:66). If a deck lip or abutment step stands higher than the vehicle origin + 0.5 m on the chord between two states, a legal drive onto a bridge is refused and rubber-bands. A convex crest with a long chord (packet gap) adds sag.
- This can't be measured here (no art). PC row: drive each Gash bridge both ways with the switch on, and grep the host log for `through the world (RimBridge`.

## 3. Rock collision exists only near the HOST player (fail-open, minor)
- fps/v66/desert/desert_game_node.gd:575-584 streams rock StaticBodies (layer 1) within 300 m of `game.player`, the host's own player.
- So a joiner more than 300 m from the host can drive through rocks with no refusal. This is fail-open (never refuses a legal drive), and buildings are not streamed this way. Worth knowing; not worth fixing now.

## 4. Other notes (no action)
- WALL runs only after the old speed/jump test passes (vehnet.gd:931), so OFF is exactly the old path. Confirmed by reading.
- The recast loop (drivewall.gd:72-84): if all 5 hits are ground tiles, it returns "" (not a refusal). This is correct, but a chord crossing more than 5 tile bodies stops testing after them. Harmless.
- `_own` excludes the vehicle and its children. Seated and rider bodies are layer 0/2 (infantry controller set_active / world.gd:409), so they can't block the ray.
- UNDER depends on the sampler matching built ground within 2 m. This is K7's point too; the PC must check craters and the Rim edge.

## Owed
- A decision on the item-1 fix (switch or not) and a gauge row for it.
- PC bridge row (item 2).
- The 2-process drive pair E1 already listed.
