# CRV17C I7: 10-minute two-process survival soak, whole stack ON vs all OFF (cloud, 13 Dec ~18:20Z). Fiction: a video game.
Tree: 8d973774 + I5 STACK_all_on_8d973774.diff (v1) + the 12 .patch files v1 left out (CRV17 3/5/6/8/9, CRV17B 3/4/5/6, A4, E4, E9; all applied clean). That is the content of v3 (checked: v3 carries the .patch items and A1/A6). Not rebased on main 895bbfae.
Run: host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env, survival desert row, 600 s after start. OFF = 53 env lines REACH_<switch>=off (off_env_53.txt, from every data flag *_v70 / crv17 json flag and every REACH_*_V70 name in the stack). Flat stand-in ground, no art, no .so, Godot 4.7.2 headless, 4 vCPU.

## Verdict: no regression from the stack in this soak. ON and OFF match on memory, frame time, errors and net counters.
| Measure | host ON | host OFF | joiner ON | joiner OFF |
|---|---|---|---|---|
| Peak RSS (sampled every 2 s) | 819 MB | 820 MB | 948 MB | 948 MB |
| Static mem at min 10 | 647 MB | 650 MB | 623 MB | 623 MB |
| Growth min 3 -> min 10 (static) | +9 MB | +10 MB | +7 MB | +8 MB |
| Objects at end | 52,534 | 52,524 | 52,047 | 52,046 |
| fps min 3-10 (headless, llvmpipe-free) | 117-142 | 118-143 | 131-143 | 133-144 |
| p99 frame min 3-10 | 17.0-32.2 ms | 16.3-19.3 ms | 16.4-17.3 ms | 16.4-17.9 ms |
| SCRIPT ERROR lines (no art: rifle.gd etc.) | 101,116 | 98,588 | 118,703 | 119,430 |
| Error sources only in ON | none | - | none | - |
| snaps_dropped / stalls | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| joiner corrections (snap / blend) | - | - | 4 / 29 | 16 / 0 |
| vehnet refused / own corrections | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
- Error sources: every SCRIPT ERROR / ERROR source file:line in ON is also in OFF at a similar count (logs/*_error_sources.txt). One source differs: dropship controller.gd:683 `safe_reset` on the joiner, 232 ON vs 140 OFF ("rotation on Nil", a no-art stand-in error that exists in both). Not a stack regression.
- Corrections: the joiner's 4 snap + 29 blend (ON) vs 16 snap (OFF) all happen in minute 4 (one event). ON blends where OFF snaps: fewer hard snaps with the stack on. One sample each, so not a measured improvement.
- Host p99 32 ms in ON minute 9 is a single-minute CPU blip on the shared 4 vCPU (fps 110 that minute); OFF minute 10 shows 118 fps. Not judged.
- Peak RSS is mostly load (minute 1-2). Both arms are flat after minute 3: +1.3 MB/min host, ~+1 MB/min joiner, the same ON and OFF.

## Limits (say what was not measured)
- 0 live soldiers the whole run in BOTH arms (the survival waves need art in the cloud), so this soak does not exercise soldiers, AI, hits, blasts or the 200-soldier load. That part stays a PC/laptop row: run soak_pair.sh on the laptop pair for 10 min ON and OFF.
- Laptop joiner floor (I8 question): the cloud joiner peaks at 948 MB ON and OFF; the stack adds 0 MB here. Real art adds far more, so I8's laptop number still has to come from the laptop.
- One run per arm.

## Files
soak_pair.gd, soak_pair.sh, rss_sample.py (put in tests/v70netpair/; needs c2_pair's SURVIVAL_JOIN.bat env reader), off_env_53.txt, logs/ (SOAK lines, RSS, error sources per process).
Run: `GODOT=<godot> bash tests/v70netpair/soak_pair.sh <label> <port> [KEY=off ...]`.
