# J5 perf-risk check of the folded-ON v70 switches (cloud, 13 Dec ~18:05Z)

Result: 1 switch is over the 0.1 ms/tick bar in its worst case (poseskip_v70, about +0.15 ms with all 200 soldiers moving), and it is a net saving once about 3 % of soldiers stand still. Everything else is under the bar, load-time only, event-only, or already measured faster in its own item. Nothing needs to be cut. These are cloud CPU numbers; official perf numbers stay on the PC.

## Bench (new): tests/v70perfbench/ri_perfbench.gd
Diff on top of I5 v3 (STACK_all_v3_on_8d973774.diff): `J5_perfbench_on_v3.diff` (test file only, no game code changes).
It runs the real module code with the switch ON vs OFF, median of 5, and flags any row over 100 us extra per tick.
Run: `godot --headless --path . --script res://tests/v70perfbench/ri_perfbench.gd` (red: `-- --control=slow` adds a 150 us spin row that must FLAG).

| switch | timed per tick | extra us/tick (3 runs) | verdict |
|---|---|---|---|
| poseskip_v70 | key per posed soldier, all 200 moving (no pose skipped) | +150, +151, +157 | FLAG, worst case only; a still soldier's pose drops 25-41 us to 2-3 us |
| desfarall_v70 | far test per soldier, 3 joiners (LAN host only) | +57, +60, +86 | ok |
| drivewall_v70 | check() per joiner drive packet, 4 vehicles | +27, +27, +28 | ok (200 static boxes here; desert tile count differs) |
| reapcap_v70 | crowd prune + log trim, once per 300 frames | +0.4 amortised (spike 122-144 us on 1 frame in 300) | ok |
| RED_CONTROL | 150 us spin | +150 | FLAG as it must |

Logs: logs/run1-3.log (green), logs/red_slow.log (red).

## Every perf_risk=yes switch in I1/CUT_NOTES.csv
- Per-tick, timed here: poseskip, desfarall, drivewall, reapcap (table above).
- Already measured in its own item: poseguard 3-28 us/frame; sightcast faster (C++); blastq 108 -> 52 us per burst; tacsort faster; sootshare 14-17 ms -> 0.6 ms; longray 200 -> 0.8-5.7 candidates per ray; camcast fewer casts; remotewatch max host tick 1.0 ms; cutsync 127,019 -> 70 sweep pairs.
- Load time only (behind the load screen, no per-tick cost): stormwarm (1.3 s llvmpipe, GPU ~10x less), poolwarm, loadgate, friendpack (sha once at boot, ~3 ms/MB), saveblobsha, edgecapsbuilt, heldtoken, mergecap (one capture per merge).
- Event only (runs on a seat change, death, join, packet or shot, not every tick): seatrace, seatshadow (but one more shadow caster for the player's vehicle, GPU cost owed on PC), deadstop, heli2once (removes a draw), frozenfix, respawnsync, beaconfirst, crv11_safecfg, netlast, brainsafe, coyoteboard, foldforce, farhitnow, survnet_noguns, crv16_desertroute, drivetop, boostfx, fps3drec (recorder, dev only).
- lancetick: moves landing of Lance rounds into _physics_process; same work, different tick (feel owed in game).
The event-only and load-time classes come from reading each item's README and diff, not from a timer here.

## Owed (PC)
GPU cost of seatshadow; real desert numbers for drivewall/camcast; the share of still soldiers in a real fight for poseskip.
