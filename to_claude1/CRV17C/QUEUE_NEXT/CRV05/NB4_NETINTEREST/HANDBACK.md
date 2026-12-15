---
id: CRV-05 NEXT10B #4 netinterest (world.gd:707 host interest filter)
from: Claude2
status: PARTIAL (measured; NOT shipped, recommend close as "measured, no win")
finished_utc: 2026-12-15T02:05Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na
---
# Per-joiner interest tiers cost the host 5.6x send time; the cheap shared version saves only ~20 % bytes on LAN at +0.4 ms a snapshot. Not shipped.

## What was tried (measured, cloud, 11273cdc + v6, snapchunk path, real host + 7 real joiner worlds, 200 soldiers over 3 x 3 km, gauge tests/v70netinterest)
1. Per joiner tiers, as NEXT10B #4 planned (near 450 m every snapshot, to 1.5 km every 4th, beyond every 20th; deaths at once; per-joiner delta bases patched with what was held back):
   - Correctness: near records exact on every snapshot (0 of 72,778 differ); ages within tier (mid 3, far 19); far deaths on the same snapshot.
   - Bytes: 49.2 vs 82.1 KB/s per joiner (-40 %).
   - Host send: **9.47 vs 1.69 ms per snapshot (median), 5.6x**, because every joiner needs its own bucket copies and encodes (snapchunk's shared encode is lost). At 20 Hz that is ~190 ms of host main-thread time a second. REJECTED.
2. One shared thinned view (tier by distance to the NEAREST player; it also becomes the delta history, so the bases stay exact and the encodes stay shared):
   - Correctness: NI-NEAR 0 / 72,778, NI-AGE 0, NI-DEATH 0, NI-TRUTH 0 / 1,456 after a still tail with 5 % loss.
   - Bytes: ack lag 3 snapshots (150 ms RTT): 78.7 vs 78.7 KB/s, **no saving**. Ack lag 1 (LAN): 62.3 vs 77.9 KB/s, **-20 %**.
   - Host send: 2.19-2.39 vs 1.82-1.91 ms, +0.4-0.5 ms a snapshot.
   - Why so small: deltas are coded against the joiner's last ACKED snapshot. A held record differs from that base until the ack passes the snapshot that last carried it, so a 4-snapshot hold saves little. And with 7 dispersed players plus the host, almost no soldier is beyond 1.5 km from every player (the far tier was empty in the rig).

## Recommendation
Close NEXT10B #4 as "measured, no worthwhile win for a LAN game".
- 78 KB/s per joiner is small for LAN; host CPU is the scarcer resource.
- The only version with a real byte win costs 5.6x host send time.
- Shipping the shared version means +0.4 ms of host time for -20 % bytes, with far soldiers moving at 5 Hz. Not worth it on the night before the stack settles.
Nothing goes to the stack, and no switch ships OFF: the code is parked as a diff only.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/NB4_NETINTEREST/
- netinterest_v70_PARKED_shared_view_on_11273cdc_v6.diff (af885213): version 2 plus its gauge. NI_ACKLAG env sets the ack lag.
- logs/g_netinterest_acklag3.txt.
Version 1 (per joiner) numbers are above; that code was replaced in place.

## If Costa wants bandwidth cut anyway
The cheaper lever is the snapshot rate for soldiers far from everyone, paired with a longer hold (every 20) at the far tier. That needs a bigger map spread than the demo has.
A PC LAN bytes/s row in a real 4-player match would settle whether bandwidth matters at all.
