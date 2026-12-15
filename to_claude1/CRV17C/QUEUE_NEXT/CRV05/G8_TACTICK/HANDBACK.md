---
id: REFILL 17 G8 (CRV-05 Determinism, next finding)
from: Claude2
status: DONE
finished_utc: 2026-12-15T01:22Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud only)
---
# tactick_v70 (ON): the tactical map's squad waypoint orders and contacts book now tick on the physics tick, not the render frame

## Which finding and why this one
CRV-05 Determinism rows, minus DEDUP (brainfixlag timeout, governor surv 612/628, replay seed) and NEXT10 (#6 cmdbudget, #10 rider hit boxes):
- floorwalk.gd:906 "far hits track current poses": checked, NOT a determinism bug. The far/near split is by player distance and the fraction comes from director ticks. Same seed, same boxes.
- brain_core.cpp:49 queued snapshot replaced: only reachable after a timed-out wait, which brainmiss_v70 (C2_RISK4_RISK5) owns.
- **tacmap3d.gd:849 (World row "contact updates depend on frame and wall clocks"): REAL.** TacMap3D._process(dt) advanced the map clock, the TACORDERS queue (the next MOVE is handed to a squad when it arrives) and the contacts book with the RENDER frame's dt. So when an order went out depended on the frame rate. Built this.
- Left for later (net, M effort): vehnet.gd:418 extrapolation from arrival time, world.gd:1064 clock estimate.

## What was done (measured, cloud, base 11273cdc + REVIEW_STACK v6)
tactick_v70 (default ON; data/v70/tactick.json; reader fps/v70/tactick/tactick.gd; env REACH_TACTICK_V70=off). On, TacMap3D._physics_process runs _sim_step (map clock, orders.tick, contacts book + heat/fog/flyer notes) on the fixed tick. _process keeps warm-up and _draw_step (pan, camera, overlays) on the render frame. Off is the old path, unchanged.
Gauge tests/v70tactick/tt_gauge.gd: the REAL TacMap3D and contacts book, a stand-in game and order queue, 600 ticks under 3 render cadences (60 fps, 144 fps, 30 fps with a 50 ms hitch every 2 s).
| arm | result |
|---|---|
| ON | **PASS**: 20 hand-outs, 20 book updates, clock sum 3005.000 in all three cadences |
| red REACH_TACTICK_V70=off (the old code) | **FAIL**: hand-out ticks A [30,59,90,120] B [30,60,90,120] C [30,60,88,118]; books 20/20/19; clocks differ |
In-game regression: tests/v70heatmap/heatmap.gd (real desert game, map opened through real input, contacts book feeds the heat map) PASS 4/4 with tactick ON and off.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/G8_TACTICK/
- G8_tactick_v70_on_11273cdc_v6.diff (sha256 38ddeebf0fad3411ec07221176a5fd3614f952ae99f1e96b048445a1fff552b8). Applies clean on 11273cdc+v6, and also after CRV05_10 replayctl. Files: fps/v66/desert/tacmap3d.gd, fps/v70/tactick/, data/v70/tactick.json, data/v70/swreg.json (+1 entry), tests/v70tactick/.
- PLAY_SAFE_add_G8.txt: set "REACH_TACTICK_V70=off"
- logs/: gauge_on.txt, gauge_red_off.txt, heatmap_tactick_on/off.txt

## Checks run
swreg GREEN; playsafe_gate tactick_v70 OK. The gate stays RED only for the existing hitfill_v70 gap, already reported. warnscan GREEN (0 new); dupkeys GREEN.

## Ready to fold in on the PC?
Apply the diff, add the PLAY_SAFE line. Optional PC row: the gauge (`godot --headless --path . --script res://tests/v70tactick/tt_gauge.gd`), plus a windowed playtest giving map orders at 30 and 144 fps.

## Questions / blockers
None. The map's fades now step at 60 Hz (physics) rather than the frame rate. Not visible at 60+ fps.
