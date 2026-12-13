# CRV17C B5 (n03): "the Drawbridge won't fly slower than 90 m/s". Verified on main 8d973774: fixed in desert play, no patch needed
Claude2 cloud, 13 Dec 2026 ~17:35Z. Fiction: a video game. Not pushed anywhere.

## Findings (from the code, confirmed by the gauge below)
- **The 90 m/s came from two places:**
  1. The old throttle-speed model's floor, minspeed_v571: 0.4 x top = 0.4 x 225 = 90 m/s for a dropship (sim/merge021/slice_flight_v571.gd player_floor, used in fps/vehicles/flight_plane.gd).
  2. Before fl_01 "oomph" (induced 3.2, thrust_static_g 0.6), max thrust was below level drag at every speed under about 115 m/s. So slowing down always ended in a sink and a stall at about 85 m/s.
- **On main (stallflight_v69 ON, fl_01 oomph numbers folded, pelican row induced 0.8 / thrust_static_g 0.8),** STALLFLIGHT.travel() overwrites the velocity, so the old floor has no effect in the desert.
- **The Drawbridge's stall speed is 63.6 m/s, not 50.** It has no own stall_mps row: vref = 0.4 x 225 = 90, stall = 90 / sqrt(lift_g 2). The 50 m/s rows belong to the Crossbow (falcon) and the Ballista (hawk).
- **Where a 90 m/s floor still exists:** anywhere stall flight does not apply. That is off the desert (stallflight desert_only 1: hangar and space), a craft with bay_scale under 1, or REACH_STALLFLIGHT_V69=off. HOVER mode is always the way to go slower than the stall speed.

## Gauge: new arm `slowlevel` in tests/v69stallflight/stallflight.gd (B5_slowlevel_gauge.diff, test only)
A steering pilot holds a level height and works the lever to ask for 70 m/s (`--at=` for another speed) for 45 s, with no pull past 16 deg of angle of attack (the stall is 18).
- PASS needs all three:
  - SLOW-SPEED: mean of the last 15 s under the asked speed + 5 and under 90.
  - SLOW-LEVEL: height change over the last 15 s under 30 m.
  - SLOW-NOSTALL: no stall in the last 30 s.
- Run: `godot --headless --fixed-fps 60 --path <tree> --script res://tests/v69stallflight/stallflight.gd -- --arm=slowlevel`
- Cloud note: move fps/assets/models/dropship.glb.import aside in an art-less tree, so the stand-in model is used.

| Run | Result |
|---|---|
| main | PASS: 71.0 m/s mean, -26.7 m over the last 15 s, never stalled; lever at 1.00 |
| RED `--control=oldmodel` (stall flight off: the old floor) | FAIL SLOW-SPEED: held at exactly 90.0 m/s with the lever at 0 |
| RED `--set=induced=3.2 --set=thrust_static_g=0.6` (pre-oomph numbers) | FAIL all three: 82 m/s, -839 m over the last 15 s, stalled |
| main `--at=66` (information) | 66.9 m/s held unstalled but sinking 2.2 m/s (-32 m over the last 15 s, just over the 30 m bar) |
All measured in the cloud, logic only (stand-in model, headless, Godot 4.7.2).

**Reading:** on main the Drawbridge flies level down to about 70 m/s, which is 1.1 x its stall speed. Under that it needs full lever and still sinks slowly, as a wing near its stall should.

## Open (Costa's call; not changed)
1. Should the Drawbridge stall at 50 m/s, like the Crossbow? That is one data line: stallflight.json values.craft.pelican.stall_mps 50. It is a feel change, so it is not applied.
2. Should the 90 m/s old-model floor go off the desert too (hangar and space)? Not in the demo's path.
