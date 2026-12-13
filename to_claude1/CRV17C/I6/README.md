# CRV17C I6: every new CRV17/17B/17C gauge run 3 times (cloud, 13 Dec ~17:55Z)

Tree: main 8d973774 + CRV17 stack + CRV17B + CRV17C patches (cloud worktree, imported, stand-in heights; no art, no native .so).
Note: this tree does NOT have STACK_CHECK/shellair_v70 in it (see B6/E2 below).
62 SceneTree gauges (gauge_list.txt), each run 3 times, 3 at once on 4 cores, default env/args.
Runner run3.py, compare an.py, table RESULTS_3RUNS.txt, all 186 logs in i6_logs.tgz.

## Headline
- **0 of 62 gauges changed verdict across 3 runs.** No flaky PASS/FAIL.
- 49 PASS x3. 11 FAIL x3, all explained below (cloud has no library/art/pair, or the gauge needs args). 2 print no verdict.
- One gauge depends on wall-clock time in its logic: **loadgate** (see below).

## Gauges that read time (machine-dependent)
| Gauge | What is timed | Cloud spread over 3 runs | Margin | Verdict |
|---|---|---|---|---|
| v70tacsort FAST | ms per frame at N=120 | 0.418-0.424 ms | bar 1.0 ms (2.4x) | Keep; on a slow laptop it could approach the bar. The SAME row (count: 300 sets, 0 differ) is the real gate. Suggest: make FAST a ratio (new < 0.5 x old full scan, both measured in the same run) instead of a fixed 1.0 ms. |
| v70stormwarm | worst frame ms after a strike | 17.8-18.8 ms | bar 50 ms, frames_over_50 = 0 | Keep; llvmpipe frames are slower than the PC, so the PC has more margin. |
| v70corrloss | ms until a dropped correction heals | 209-228 ms | limit 1000 ms | Keep; counts already printed (corrections sent 2, dropped 1). |
| v70remotewatch | max host tick (info only) | 0.3-0.7 ms | not scored | Fine; verdict uses tick counts (774 ticks), not ms. |
| v70loadgate | the gate itself runs on Time.get_ticks_msec() (cap 1.5 s, stall 1.0 s, hard 5 s scaled down) | FAIL x3, but the reason text moved (run 1 "hard 5 s at 5.02 s", run 2 "stalled 1.0 s at 5.02 s") | none | **Machine-dependent.** In the cloud the first frames take seconds (script loads), so EARLY and PROGRESS rows trip the stall timer. Suggest: drive the gate with a fake clock (inject now_ms) so the rows count steps, not wall time. Not changed here (owner's gauge). |
| v70poseguard bench | cost bench, "not a gate" | hangs to the 300 s timeout without reach_soldier library | n/a | PC only; prints nothing in the cloud. |

## Stable FAILs and why (all x3, same text)
- **crv17c_b6_bull_treb70, crv17c_e2_airhit:** fail only because shellair_v70 (STACK_CHECK/shellair_v70) is not in this tree; E2's own README shows the same 260 cap with SHELLAIR off. Run them on a stack that includes shellair_v70.
- **v70poseguard, v70sightcast:** need the native libraries (reach_soldier / reach_sight); FAIL NOCLASS / library MISSING in the cloud. PC/laptop rows.
- **v70board ri_famboard, v70fps3drec, crv17b p13_bootmem (no verdict):** full desert boot; BRAINTHREADS library missing and no art in the cloud.
- **v70capsplace:** no Anvil art (added=0 of 10; its own README used 1-triangle stand-in GLBs).
- **v70netpair c2_pair, v70respawnsync:** "net off": these are halves of a 2-process pair; run with their .sh (tests/v70netpair/c2_pair.sh, tests/v70respawnsync/run_pair.sh).
- **v70friendpack:** needs FP_ROW=noreplace|badsha|nosidecar (default row has no sidecar, so it fails by design).

## Not run here
.sh/.py gauges (g17_precut.py, brainrace.sh, c2_pair.sh, run_pair.sh): pairs/TSan, run once each in their own items.
