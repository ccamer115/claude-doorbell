---
id: OFF backlog friendline_v70 -> ON (CRV04 D burn-down, Costa 14:07Z no-OFF rule)
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: DONE (ON)
finished_utc: 2026-12-14T14:22Z
machine: cloud
base: PC main fec5a422 (diff applies clean on 59058ca9)
---
# friendline_v70 ON: Marines hold fire when a LAN friend stands on their shot line

## What it is
MON_2 item 4a (Gemini CRV-03 #9, "UNSC AI shoots through LAN joiners"). On the host, after the brain's own friendly-line answer, the joiners' bodies are tested with the host player's rule: a 0.75 m capsule round the shot line. It landed OFF on main only because "cost with a friend joined not timed yet".

## The diff (2 files)
- data/v70/friendline.json: flag false → **true**; the _comment notes the ON reason.
- tests/v70friendline/fl_on.gd (new gauge). It has no override: the switch comes from the data and the env, as the game reads it.

PLAY_SAFE: `set REACH_FRIENDLINE_V70=off` (PLAY_SAFE_line.txt).

## Gauges (gauges/)
- fl_on: **FLON PASS**.
  - DATA: reads ON.
  - HOLD: a real world.gd host with a joiner on the line, so the Marine holds.
  - FREE: the joiner 3 m off the line, so the Marine fires.
- Red, env REACH_FRIENDLINE_V70=off: **FLON FAIL bad=2** (DATA, HOLD).
- The MON_2 gauge tests/v70friendhost/g_friendhost.gd on fec5a422: PASS on, FAIL bad=2 in its red arm.

## Cost (measured in the cloud, FLON-COST, 200k calls per arm)
| joiners | added per Marine shot decision |
|---|---|
| 0 | 0.66 µs |
| 1 | 1.43 µs |
| 3 | 2.33 µs |

Single player and a joiner's own game have no host world, so the test returns on its first lines there.
Worst case: 100 Marines × 10 shot decisions a second × 2.3 µs ≈ 2.3 ms per second ≈ **0.04 ms a frame** at 60 fps. This load figure is a GUESS; the per-call times are measured.
The laptop pair timing from MON_2 is still owed. It only needs to run if Costa wants a frame number; nothing here points to a cost.

## Not changed
brain.gd and friendline.gd: the code landed on main already. Only the data default moves.
