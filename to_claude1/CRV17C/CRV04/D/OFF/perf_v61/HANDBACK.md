# OFF row perf_v61 (V61 PERF): ON in data (2026-12-14T16:12:32Z, cloud, base PC main fec5a422)
Diff perf61_ON_on_fec5a422.diff (2 files): data/v61/perf.json perf_v61 true; new tests/v61perf/g_perf61.gd. git apply --check clean.
stutter_readout_v61 was already ON. Values unchanged: npc_total 0 (npc60's own 60, no count change), step_cap 0 (engine default, no change), half_motion true, near_m 30, screen_m 60, pin_ticks 15.

## What ON does (first-person hangar fight only; nothing in sim/ or the desert reads it)
- Half-rate legs: a soldier with no player within 30 m and not on screen within 60 m steps his legs every second tick with a doubled delta (brain, gun, hit boxes stay every tick). Two-seat host: off (net_wrap). NOT stacked on soldierclock30_v66 (ON): when the 30 Hz soldier clock runs, these modes are skipped, so in today's tree the half-rate legs mostly do nothing.
- Pinned soldiers (sliding into a vehicle, not moving 1 cm for 15 ticks) step every fourth tick until free; map (floorwalk) soldiers are never pinned.
- Doors skip re-setting leaves that did not move; weapon strip re-layout only when its key changes; npc60 grid get_meta without an engine error.

## Checks (cloud)
- New gauge tests/v61perf/g_perf61.gd (stand-ins): HALF (far: modes 1,2,1,2...), NEAR (player 10 m: all 0), NOPL (no player: half-rate) -> PASS 3/3.
- Red REACH_PERF_V61=off: HALF + NOPL FAIL (all 0).
- fight_harness (R23 hangar, seed 1, 40 s, 22 soldiers): AI log byte-identical ON vs base, 0 new script errors (the 30 Hz clock takes precedence, as the code says).
- tests/v61/test_gait.gd and test_gait_r7.gd: watchdog FAIL in the cloud both ON and OFF (stand-in bodies): not judged here.

## PLAY_SAFE (sent to the 6f thread)
set "REACH_PERF_V61=off"

## Deciding PC rows (owed, dated)
- SPIKES61 3-minute --land row (windowed, Spirit wave card) ON vs off + GAIT and GAITR7 on the PC: 14 Dec evening PC slot, fallback Tue 15 Dec laptop slot. Turn back only if GAIT goes red or frames over 33 ms rise.
