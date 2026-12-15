---
id: REFILL20 J10 (RESCORE_v7b fix 10)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~06:10Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# perfmon_v70 ON: in-game frame ms p50/p95/p99, hitch count, per-system ms and per-peer RTT/loss, as custom monitors and on the desert readout

## What was done
Switch perfmon_v70 (default ON; PLAY_SAFE `set "REACH_PERFMON_V70=off"`; data/v70/perfmon.json, fps/v70/perfmon/perfmon.gd):
- One node (attached by the desert readout, desert_game_node.gd) keeps the last window_frames (600) frame times (wall clock between frames).
- It works out p50/p95/p99, the worst frame, and hitches (> hitch_ms 33.4) since the start and in the window.
- Once a second it reads the director's own timers (t_squads/soldiers/relax/bolts_us) as ms a frame, and ENet RTT ms + loss % per peer: the host sees every joiner in the roster, a joiner sees the host.
- 12 Performance.add_custom_monitor entries under reach/ (frame_p50/p95/p99/worst_ms, hitches, hitches_window, ai_squads/soldiers/relax_ms, bolts_ms, net_rtt_max_ms, net_loss_max_pct). The review counted 0 before.
- The desert readout gains lines like: "10.0 ms p50  20.0 p95  50.0 p99  worst 50  hitches 12 (10 in 10 s)", then "AI squads ..  soldiers ..  relax ..  bolts .. ms   physics .. process .. ms", then "peer N 38 ms 0.0% loss".
Measuring only: nothing in the game reads it. Not done: stallwatch.gd is still unloaded (env-only), and the heartbeat line has no new fields.

## Where it is (CRV17C/QUEUE_NEXT/J10_PERFOVERLAY/)
- perfmon_v70_on_11273cdc_v6v7b_soldraw_hotalloc.diff (on v7b + GEMINI4 + J11; code hunks need none of them).
- COMBINED_soldraw_hotalloc_perfmon_on_11273cdc_v6v7b.diff, PLAY_SAFE_11273cdc_v7b_soldraw_hotalloc_perfmon.bat, logs/, SHA256.txt.

## Checks run
- Gauge tests/v70perfmon/g_perfmon.gd PASS 6/6:
  - LIVE: real frames counted.
  - PCTL: 600 known frames give 10/20/50 ms, worst 50, 12 hitches.
  - MONITORS: reach/frame_p95_ms reads 20.
  - SYSTEMS: 1.00 / 2.00 ms a frame.
  - PEERS: a real ENet server + client on 127.0.0.1 reads RTT 38 ms, loss 0%.
  - READOUT: the lines carry all of these.
- Red `-- --control=off`: FAIL 6/6.
- Gates: all GREEN. growscan got 2 baseline rows with a reason (sys_ms/_sys_prev, bounded by the 4-entry SYS list).

## PC rows owed
- C25 PERFMON look (5 min): desert host + 1 LAN joiner.
  - The readout shows ms/p95/p99/hitches on both machines, and the joiner's RTT row on the host.
  - p95 must be within ~10% of the PC's own frame graph.
  - A forced hitch (alt-tab) must add to the hitch count.

## Questions / blockers
None.
