# R6 (refill 28): soldier cap 140 vs 200, frame time with soldraw + joltbody + hotalloc ON (cloud proxy)
Claude2 cloud, 15 Dec ~07:55Z. Tree: 11273cdc + v6v7c (a9510084) + I6, near-PC rig. Tests only, nothing shipped. Fiction: a video game.

## Short answer for Costa's "200 if timing says okay"
**200 costs about +28% frame time over 140 in the same fight (sim side).** On the cloud core: mean 40.9 -> 52.3 ms (+11.4), p95 71.0 -> 88.8 ms (+17.8).
Draw side is already flat: soldraw_v70 holds soldier draws at 701 at both 140 and 200 (GEMINI4, measured). So the C20 decision is a CPU question.
Scaled to the PC (GUESS, see below): 200 = mean ~19 ms / p95 ~33 ms; 140 = mean ~15 ms / p95 ~26 ms. Against the C20 bars (mean <= 8.33, p95 <= 16.7) **both 140 and 200 would miss**,
so if C20 runs and fails, the bars, not the switch set, decide: the PC row is still the only real answer.

## Measured (cloud, one pinned core, headless --fixed-fps 60, AIBUDGET Kerel fight, AIBUDGET_UNSC_SQUADS=21 = 7 players x 12 Marines, --shakeout, ABAB 3 rounds)
| arm | alive mean (start..end) | frame mean ms (r1/r2/r3) | avg | p95 ms (r1/r2/r3) | avg | ai_ms | soldiers_ms |
|---|---|---|---|---|---|---|---|
| n=140 | 127 (139..115) | 40.50 / 44.42 / 37.76 | 40.9 | 71.11 / 76.71 / 65.11 | 71.0 | 15.5-18.6 | 24.6-29.2 |
| n=200 | 150 (200..111) | 51.85 / 54.12 / 50.84 | 52.3 | 88.62 / 92.30 / 85.58 | 88.8 | 20.3-21.7 | 34.6-37.1 |
| n=100 (scale run, default squads) | 94 | 29.40 | | 44.36 | | 12.7 | 20.3 |
Every round 200 > 140 (no overlap). Shots 1,105 vs 2,429 per window. Logs: logs/ (one AIBUDGET line per run), logs/run.sh.

## What is a guess
- **PC scale factor 0.37** = PC AIBUDGET n=100 p95 16.38 ms (Claude1, 2 Dec, older build) / cloud n=100 p95 44.36 ms (today). Different builds and a different fight mix: treat the PC numbers above as +-30%.
- **joltbody_v70 is inert here**: the tree runs Godot Physics (project.godot sets no engine); it only acts when the PC boots Jolt. JOLT71 measured its saving there (100 soldiers: physics 0.31 -> 0.11 ms).
- **hotalloc_v70** is ON in both arms (data); its share is not split out.
- The 200 arm thins fast (200 -> 111 alive in the window; mean 150), so the real survival ceiling (survadmit holds the cap) would cost more than this window shows: per alive soldier about +0.5 ms cloud (~+0.18 ms PC, guess).

## PC row (unchanged): GEMINI4/SOLDIERCAP_AB.bat (C20), quiet PC. If it FAILS only the mean bar, a 160-170 cap is the middle step to try (data only, survadmit total_max).
