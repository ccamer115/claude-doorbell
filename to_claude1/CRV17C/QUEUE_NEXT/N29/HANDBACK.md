---
id: N29 (N2 NEW_ITEMS, via refill 31 V7): flightvel audit (Gemini F31)
from: Claude2
status: DONE (audit + fix; PC row owed)
finished_utc: 2026-12-15 09:25Z
machine: cloud (tree /home/user/w/w7 = 40c89b29 + v7d + W7)
---
# Audit found a real bug: under stall flight, a stalled jet's reported airspeed read 15.8 m/s low. Fixed by onevel_v70 (ON)

## The order in flight_plane.gd FLIGHT tick (what writes velocity / nose / plane_speed)
| # | step | writes | under STALLFLIGHT (desert, piloted) |
|---|---|---|---|
| 1 | base: velocity = nose x plane_speed | velocity | replaced by 7 |
| 2 | ZKEEP2 travel | velocity | replaced by 7 |
| 3 | FLYFEEL travel | velocity | replaced by 7 |
| 4 | StallV69.old_pre | remembers the nose | |
| 5 | **BFJetStall.tick** | plane_speed, velocity, nose push, **meta sink** | velocity and nose are thrown away (6, 7); **the sink stayed** |
| 6 | StallV69.old_post | puts the nose back (by design, v1.4h) | |
| 7 | BOOST, StallV69.travel | velocity from its own state s.v; plane_speed = v.nose | the real model |
| 8 | after the move: plane_speed = v.nose, ZKEEP2 after, **JetStall.airspeed_after** | plane_speed minus sink x sin(nose down) | **the stale sink was taken off** |

Gemini was half right: old_post undoes jetstall's nose push on purpose, and the velocity is stall flight's on purpose. The bug is step 8.
JETSTALL kept building a sink on a craft that stall flight was flying, and airspeed_after then took that sink off the airspeed that
everything else reads (HUD speed, BOOST, FLYFEEL after_move, the landing checks, JETSTALL's own next tick).
Measured (cloud, tests/v69stallflight nostop flight, Sabre): the speed along the nose minus plane_speed was 15.81 m/s at tick 3252
(nose -27.8 deg, sink 33.9 m/s), with a sink on 981 of 3,253 ticks. Dropships (Drawbridge) are not affected (JETSTALL never applies to them).

## Fix: onevel_v70 (ON, PLAY_SAFE `set "REACH_ONEVEL_V70=off"`)
A craft that STALLFLIGHT flies this tick skips JETSTALL, and its sink is set to 0. Every other craft (stall flight off, a skipped craft,
off the desert, unpiloted) keeps JETSTALL exactly as before. Files: fps/v70/onevel/onevel.gd, data/v70/onevel.json, 2 lines in
fps/vehicles/flight_plane.gd, a new psgap arm in tests/v69stallflight/stallflight.gd, a swreg entry, a tier row, and regenerated docs.

## Checks
- psgap arm (`--arm=psgap --craft=sabre`): PASS. Red `REACH_ONEVEL_V70=off`: FAIL (PSGAP-AIRSPEED, PSGAP-NOSINK), rc 1.
- Other stall-flight arms with it ON, for the Drawbridge and the Sabre: nostop, dive, climb, topspeed and handsoff all PASS.
  The lance arm FAILS identically with onevel ON and OFF, so that failure was already there: default craft LANCE-STALL 50 vs 75; --craft=sabre LANCE-TURN slowest 118.
  It is noted for the flight owner and not touched here.
- Gates green: swreg, swdoc, swman, hdr, gaugecov, dupkeys, u5scan, ticklint, rmflag, offaudit.
- flight_tape golden: the Drawbridge is a dropship, so JETSTALL never applied; no change expected (not re-run).

## Diff
`n29_onevel_on_v7d_w7.diff` on 40c89b29 + REVIEW_STACK_v7d + W7 (w7_tac3d_on_v7d.diff). It shares swreg/tier/docs with W7, so apply W7 first.

## PC row
Fly the Sabre in the desert and shut the throttle until it stalls into a dive. The HUD speed should follow the real speed, with no ~15 m/s drop.

## Correction (lance arm), measured on w7 tree with --craft=sabre
The earlier "LANCE-STALL 50" came from running the arm on the default Drawbridge (its stall is 50). The arm is meant for --craft=sabre:
- ON (default): LANCE-STALL 75.0 PASS, LANCE-CLIMB PASS, LANCE-TURN FAIL (slowest 118 m/s, wanted >120, 0 stalled ticks).
- REACH_ONEVEL_V70=off: identical (onevel is not the cause).
- REACH_STALLREVIEW_V70=off: all PASS (top 325, turn slowest 130).
Cause: Costa's STALLTABLE verdict (15 Dec 01:52Z) set the Lance top to 260 (shift 300) from 325. A slower top bleeds the 60 deg turn to 118 m/s.
The Lance still never stalls in the turn (43 m/s above its 75 stall). The 120 threshold was picked against the old 325 top.
Not changed: whether to re-base the threshold (e.g. scale by top, or vmin > 1.5 x stall) is a gauge call for the stall thread; no game number touched.
