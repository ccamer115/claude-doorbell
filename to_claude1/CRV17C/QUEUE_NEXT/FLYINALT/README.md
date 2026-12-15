# FLYINALT — survival fly-in starts 40 % lower (Costa 15 Dec 2026 01:58Z, G21b: "a little too high. Bump it down by another 40%"). Fiction: a video game.
Base: PC HEAD 11273cdc + REVIEW_STACK v6. DATA ONLY, no switch (so no PLAY_SAFE line): data/v69/flyin.json
- start_alt_mode "top" -> "agl"; start_agl_m 300 -> 4105 (= 0.6 x 6,841 m over the ground in Costa's run; world 7,000 under "top").
- 'agl' was already a documented mode in flyin.gd:205-214 (start = highest ground on the first 800 m in + start_agl_m); box top 7,200 is not reached.
- Only these two keys + one _comment sentence. start_dist_m (the 15.6 km vs 9,000 question) is the other thread's ("Sweep errors and perf suspects on main"); not touched.
- air_start (padspawn/hawkfix buy-pad starts, 1 km over the pad) is not the fly-in: unchanged.
## Heights: BEFORE 7,000 m world / 6,841 m over the ground (Costa's PC run). AFTER 4,105 m over the ground (cloud, flat stand-in ground: spawned 4,105).
## Gauge tests/v70flyinalt (real game main.tscn, survival fly-in): run.sh
- start PASS: spawned 4105 m over the ground. Red (--old: mode top, margin 200) FAIL: 7000 m.
- entry PASS (new tops from STALLREVIEW, Drawbridge 160/200, stall 50): hands off from the start at -20 deg down to 600 m in 49 s, lowest 162 m/s (bar 0.8 x stall = 40); then level, full lever 20 s: lowest 172 m/s, no crash. Red (--old --set=start_mps=20) FAIL (23 m/s < 40).
- Trebuchet/Crossbow/Ballista never fly the fly-in (craft_actor pelican).
