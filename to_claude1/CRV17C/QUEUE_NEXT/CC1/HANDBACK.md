# CC1 host CPU at 6 players: top 3 = soldier AI, the demo tick, terrain collide. The cheapest fix shipped: flipscan_v70 ON (flip check at 10 Hz) cuts the host's flip scan from 55.6 to 12.3 ms/s.
Cloud, 15 Dec ~11:50Z, base 40c89b29 (cloud stand-in art). Real ENet, host + 5 headless joiners, joiners at nice 19 so the host gets its share; survival clock started at 7:00 (REACH_SURVIVAL_START_S=420).

## Profile (tests/v70joinerlean JL_PROF=1)
Every scripted node that processes is switched off and called from a driver, timed, and grouped by script. Inside demo.gd and session.gd there were extra scratch timers; they are removed again in the diff.
Numbers are ms of host CPU per second of wall time. This 4-core box is contended (host 6.7-7.4 fps, 50-60 physics ticks a second), so absolute values run high. The ranking is the point.
| rank | system | ms/s | inside |
|---|---|---|---|
| 1 | soldier AI (merge02/director.gd) | 397 | t_soldiers is 95 % of the director's own phase timers (per-soldier tick); squads/relax/bolts are small |
| 2 | demo.gd physics + frame | 166-189 | flip scan 52-60, vehicles tick 36-77, fx.tick 34-43, HUD update 12-23, combat 3-6 |
| 3 | terrain_collide.gd | 69 | the moving collider tiles under bodies |
| next | session.gd (packets) 59, vehnet 35, vehsweep clips 35, surv 34, desert_game_node 31, world 26 | | session: T_INPUT 22, T_VIEW 11, T_VVIEW 9.5, T_SNAPACK 6 |

## Fix: flipscan_v70 (ON; PLAY_SAFE `set "REACH_FLIPSCAN_V70=off"` after SKINJOB)
- flip.gd tick (flip-eject: every seat host's family, tilt rule and up vector, plus the NPC crew check) ran every physics tick on every machine.
- A flip needs 1.5 s lying flipped before anyone is thrown out, so the scan now runs every scan_s (0.1 s). Each flipped host's settle clock gets the whole time since the last scan, so no time is lost: the gauge measures 2.000 s after 2 s.
- An ejection comes at most 0.1 s later. The E-hold flip still runs every tick.
- Measured:
  - Gauge (60 hosts, real flip.tick): 0.64-0.87 ms a tick before, 0.15 ms after.
  - Real 6-player pair, host d.flip: 55.63 -> 12.33 ms/s (-43 ms/s, -78 %). demo.gd 188.9 -> 155.7 ms/s. Host physics ticks in 120 s: 5,583 -> 5,858 (+5 %).
- Joiners run the same scan, so they save too.

## Why not the bigger two (GUESS; for the queue)
- Soldier AI (397 ms/s): t_soldiers is the per-soldier tick. Real work, already C++-assisted (brainscan / reach_ai); a cheap cut would change AI behaviour, so it was not done here.
- terrain_collide (69 ms/s): tile moves under every body; worth a look as a follow-up (CC1b).

## Files: CC1_flipscan_on_40c89b29.diff (sha 36cceef8, 11 files)
- Game: fps/v59/feelb1/flip.gd (+5).
- Switch: fps/v70/flipscan/flipscan.gd, data/v70/flipscan.json, plus swreg and docs.
- Gauge: tests/v70flipscan/{g_flipscan.gd, run.sh}.
- Profiler: tests/v70joinerlean jl_probe/jl_lan (JL_PROF, JLNICE), jl_prof_driver.gd and jl_t.gd. jl_t is only a timer helper; no game file calls it.
- Bat: PLAY_SAFE_40c89b29_v7d_flipscan.bat, sha 2808b3ad.

## Checks
- Gauge tests/v70flipscan/run.sh: ON passes FS1-FS4. The red (env off) fails FS1 (120 scans in 120 ticks) and FS3 (no saving).
- tests/v59/test_flip.gd and v68tiltsafe fail identically ON, OFF and on the base: the cloud rig has no hangar setup.
- Quick gates: hdr, swreg, swdoc, u5scan, growscan and deadcode are GREEN. gaugecov (2 rows) and batdead are the same as the base.
