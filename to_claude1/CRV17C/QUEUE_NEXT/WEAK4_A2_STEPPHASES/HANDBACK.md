---
id: WEAK4 A2 (RESCORE 40c89b29, area 1 Architecture, move 3: director.step as an explicit phase list)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~09:55Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# stepphases_v70 ON: director.step runs STEP_PHASES, 17 named phases in a fixed list; the call log is identical to the old body, tick for tick

## What was done
- fps/merge02/director.gd step(): when the switch is ON it runs STEP_PHASES, an ordered const list built once as Callables. The phases, in order:
  - _ph_clock, _ph_arrivals, _ph_recasts, _ph_store_sync, _ph_brain_tick, _ph_squads, _ph_soldiers, _ph_store_end, _ph_relink,
  - _ph_spacing, _ph_bolts, _ph_timers, _ph_tracers, _ph_reap, _ph_shot_events, _ph_telemetry, _ph_objectives.
- Each phase holds the old body's statements for that part, unchanged and in order.
- The values one phase hands to the next (the 30 Hz clock parity and the timer stamps) live in _sp.
- New hooks get a phase in the list, not an inline line.
- OFF (PLAY_SAFE `set "REACH_STEPPHASES_V70=off"`): the old body, kept word for word as _step_v69.
- Cost: 17 Callable calls a tick (negligible; not timed).

## Where it is (CRV17C/QUEUE_NEXT/WEAK4_A2_STEPPHASES/)
- stepphases_v70_on_40c89b29_S3_red40c_tunebake.diff: on top of the earlier three.
- S3_red40c_tunebake_stepphases_on_40c89b29.diff: all four, on plain 40c89b29.
- PLAY_SAFE_40c89b29_tunebake_stepphases.bat, logs/, SHA256.txt.

## Checks run
- Gauge tests/v70stepphases/g_stepphases.gd: two real directors with the same logging stand-in squads and soldiers. One ticks with the phase list, the other with _step_v69, for 240 ticks each.
  - ORDER: 1,893 calls each, identical call for call, with and without --desert.
  - STATE: the same clock, ticks, reaped soldiers and shot events; the timers are counted.
  - LIST: the list ran.
- Reds:
  - --control=off: LIST FAIL.
  - --control=swap (squads and soldiers phases swapped): ORDER FAIL (1,897 vs 1,893 calls).
- boot_world golden (play env): the ON dump == the OFF dump (cmp). The cloud boot has no soldiers (no art), so the gauge is the real check.
- Gates GREEN on the 4-diff tree: swreg, hdr, swdoc, dupkeys, gaugecov, growscan (1 row with reason), exledger, rmflag, u5scan, deadcode, playsafe 285, ticklint, PERFLOAD-SCAN, tunebake. warnscan is GREEN with the WARNSCAN_40C diff on top.

## PC rows owed
- C28 (info): replay determinism tests/v70replay A/B with ON vs REACH_STEPPHASES_V70=off on the PC (real soldiers); expect byte-identical dumps.

## Questions / blockers
None.
