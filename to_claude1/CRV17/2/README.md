# CRV17 item 2: aatgt_v70 (joiner AA missiles home on the same craft as the host's)

Base: 8d973774 + item 1 (the switch lives in item 1's data/v70/survremote.json and survremote.gd).
- aatgt_v70_on_8d973774_plus_item1.diff = item 2 alone, on top of CRV17/1.
- items1+2_combined_on_8d973774.diff = both in one (also applies clean on ac57a0e2).
Switch: data/v70/survremote.json flags.aatgt_v70 = true; env REACH_AATGT_V70=on|off wins. Host and joiner must agree (same build/data does).

## Diagnosis
survnet host sends each turret shot as an AUTOSHOT row (src, slot, flags, origin, velocity): no target. On the joiner, _join_autoshot builds the
drawn round with fw "missile" but no "tgt"; fortweap.step steers on bg._track(r) = r.tgt, which is null, so the joiner's drawn missile flies straight.

## Fix (fps/v68/survnet/survnet.gd)
- Host: when the shot's turret has a target craft, flags bit AS_TGT (32, free) is set and one u8 follows the velocity: 1+i = survival ship i
  (Cicada), 101+i = bomber i (Dragonfly), the index into surv.ships / surv.bombers (built in the same order on both ends). No target / ground target: no bit, no byte.
- Joiner: reads the byte only with the bit, resolves it to its own copy of the craft, sets rd.tgt for a missile. Counter tur_tgt_rx.
- OFF = the old row bytes exactly (bit never set, no byte). Drawn only: damage stays the host's, as before.

## Gauge: tests/v70aatgt/ri_aatgt.gd (gauge.txt)
One process, real code both ends: survnet host _tur_host -> _tur_shot_auto -> AUTOSHOT buffer caught at _to_all, fed to a second survnet's real
_join_autoshot with its own survival stand-in (same pools, other nodes).
- ON: PASS: drawn missile tgt = the joiner's bomber 2, turns 23.3 deg toward it in 10 ticks of fortweap.step.
- RED REACH_AATGT_V70=off: FAIL (tgt null, 0.0 deg).
- tests/v68_survnet/parse.gd + parse2.gd still PASS. 0 parse errors.
- Not run: a real 2-process LAN pair with live waves (tests/v69lan/turret_sync.gd is 240 s+ and needs aircraft in range).
