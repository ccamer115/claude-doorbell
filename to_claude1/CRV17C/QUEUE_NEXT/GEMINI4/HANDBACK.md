---
id: CRV05-GEMINI item 4 (soldier draw guard)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~05:00Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# soldraw_v70 ON: soldier draws stay bounded at any soldier cap (200 near soldiers: 4,061 -> 701 draw calls); the cap stays 140

## What was done (measured vs guessed)
Gemini found two unbounded paths (fps/v66/crowd/crowd.gd, fps/v66/desert/drawbudget.gd):
- inside crowd_near_m (60 m) EVERY soldier draws his own posed model (~19-23 rigid parts while units_skin_v66 is off), so draws grow with the cap;
- past soldier_full_m (300 m) the desdraw card AND the CrowdV66 MultiMesh body both draw (double draw), and each card made its own material.
Switch soldraw_v70 (default ON, NO-OFF rule; data/v70/soldraw.json; drawing only, hit boxes ride the sim rig hitbox_sim_v63, brains/sim untouched):
1. Only the nearest near_full_max (32, GUESS, data number) soldiers keep their own models inside 60 m; the rest of the near crowd joins CrowdV66's shared lists like a far soldier (ranking from last frame's distances).
2. A soldier whose card is in its range is drawn by the card alone (no MultiMesh body behind it).
3. Cards share one material per side.
survadmit total_max NOT touched: 140 (Costa's ruling, until C20 passes).

Measured (cloud, opengl3 renderer, stand-in soldiers with 20 parts each, + 60 carded soldiers at 400-900 m; logs/draws_v7b.txt):
| near soldiers | OFF draws | ON draws | own models OFF/ON |
| 140 | 2,861 | 701 | 140 / 32 |
| 200 | 4,061 | 701 | 200 / 32 |
Not measured: frame time on the PC (C20), the real Firebase look.
Trade-off to look at on the PC: soldiers 30-60 m away beyond the nearest 32 show the crowd's walk/frozen pose (no aim/fire pose), as soldiers past 60 m already do.

## Where it is (CRV17C/QUEUE_NEXT/GEMINI4/)
- soldraw_v70_on_11273cdc_v6v7b.diff: on plain 11273cdc + REVIEW_STACK_v6v7 (v7b, 35c1a255). For the v7b/v8 stack.
- soldraw_v70_on_11273cdc_v6_lf_wb_flyinfog.diff: same code on v6+loadfinish+wavebudget+flyinfog (only swreg.json/docs differ; code hunks apply clean on v7b too).
- PLAY_SAFE_11273cdc_v7b_soldraw.bat (v7 bat 36214d2c + `set "REACH_SOLDRAW_V70=off"`), PLAY_SAFE_11273cdc_v6_lf_wb_flyinfog_soldraw.bat.
- SOLDIERCAP_AB.ps1/.bat v2 (C20 with -GuardOff info arm), logs/, SHA256.txt.
- Files: data/v70/soldraw.json, fps/v70/soldraw/soldraw.gd, fps/v66/crowd/crowd.gd, fps/v66/desert/drawbudget.gd, tests/v70soldraw/{g_soldraw.gd, r_draws.gd}, swreg + docs.

## Checks run
- Gauge tests/v70soldraw/g_soldraw.gd (headless): PASS 3/3 on v7b and on the flyinfog tree. NEARCAP 32 own models at 140 AND 200, nearest kept; NODOUBLE 0 bodies behind 60 cards; SHAREDMAT 2 materials; CAP140 info 140.
- Red `-- --control=off` (REACH_SOLDRAW_V70=off): FAIL NEARCAP (140/200 own models), NODOUBLE (60), SHAREDMAT (60).
- Neighbours: mergecap PASS, reapcap PASS. crowd_handoff needs the desert nav grids (not in the cloud tree, same both arms).
- Gates on v7b: swreg, hdr, swdoc, dupkeys, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, playsafe (254 switches), warnscan all GREEN.

## PC rows owed
- C20 (unchanged pass rule, now with the guard ON): run GEMINI4/SOLDIERCAP_AB.bat (replaces PCTIME copy; same bars: n=200 mean <= 8.33 ms, p95 <= 16.7 ms). -Apply on PASS only moves total_max 140 -> 200. Optional info arm: `SOLDIERCAP_AB.ps1 -GuardOff` (guard off, never with -Apply) to show the guard's share.
- C20b (look + tune, manual, 5 min): desert survival at the Firebase, guard ON vs PLAY_SAFE. Watch 30-60 m soldiers in a crowd (pose drop OK?) and the draw counter. If the pose drop shows, raise near_full_max (data number); 48 = ~1,000 rigid draws.

## Questions / blockers
None. near_full_max 32 is a guess for the PC row to tune.
