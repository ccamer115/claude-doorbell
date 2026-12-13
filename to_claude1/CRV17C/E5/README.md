# Backlog E5 (vehnet.gd:460/480, Astra #9 "a lost correction leaves a driver out of sync"): REFUTED with a repro. No game patch. Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. Base 8d973774 + CRV17 stack (vehnet.gd unchanged by the stack). Nothing pushed.

## What the code does (read, then measured)
True: `_send_snap` erases corr_due before the unreliable send, and refused states inside the correction window are absorbed without a new one.
But the joiner sends its drive state EVERY tick (also when standing still), and `_host_drive` judges each against the pose the correction set.
So once the window ends (1.5 RTT + 75 ms, 120-400 ms) the next state from the uncorrected joiner is refused again and a NEW correction is queued.
A lost correction costs one more window, not a lasting desync.

## Repro gauge tests/v70corrloss/ri_corrloss.gd (gauge.txt; real vehnet host code, stand-in session that drops corrections)
Joiner stuck 40 m off (a refused teleport), stationary, RTT 40 ms, snap 20 Hz:
| Corrections lost | Corrections sent | Joiner back after | Verdict |
|---|---|---|---|
| 0 (baseline) | 1 | 60 ms | PASS |
| 1 | 2 | 213-226 ms | PASS |
| 3 | 4 | 514 ms | PASS |
| all (red control) | 7+ in 3 s | never | **FAIL** (gauge sees a driver that never comes back) |
Each extra loss adds ~150 ms (window 135 ms + the next snap). With RTT 250 ms the window caps at 400 ms, so about 0.45 s a loss.

## Verdict
No patch: a reliable resend would add ordering/latency for a case that already heals in a few hundred ms. Kept the gauge as a regression test
(`E5_corrloss_gauge_only.diff`, test file only, applies clean on 8d973774): RECOVER_MS (default 1000) is its bar.
