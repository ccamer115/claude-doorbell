# CRV-05 risks 4 and 5 (Claude2 cloud, 15 Dec ~01:45Z): two switches ON, gauge + red each, for v7
Base: 11273cdc + REVIEW_STACK v6 (cloud tree /home/user/w/n6 = 11273cdc + REVIEW_STACK_v6_on_11273cdc.diff + rig). DEDUP.md verdicts: #4 NEW, #5 PARTLY (our brainfixlag).
Diffs (SHA256.txt):
- vehstale_v70_on_11273cdc_v6.diff (531b0f97): risk 4, applies on v6.
- brainmiss_v70_on_11273cdc_v6_after_vehstale.diff (668bd1dd): risk 5, applies on v6 + vehstale (the two swreg entries append at the same place).
- CRV05_r4r5_combined_on_11273cdc_v6.diff (552821ca): both, applies on v6.
PLAY_SAFE lines: `set "REACH_VEHSTALE_V70=off"` and `set "REACH_BRAINMISS_V70=off"`.

## #4 vehstale_v70: an older update can no longer hide a live vehicle
Cause (read): vehnet._join_snap applied each row's flags (survnet hidden bit, occupied, pilot flag, the own-vehicle F_CORR snap) before its stale-stamp check, which guarded only the pose buffer.
Fix: fps/v70/vehstale/vehstale.gd fresh(vn, i, hm), one line in _join_snap: a row older than the last applied row for that vehicle is skipped whole (stats.stale_rows). A row more than reset_ms (5000) older = a new host clock (restart / u32 wrap) and is accepted, so nothing freezes after a host restart.
Gauge tests/v70vehstale/g_vehstale.gd (the real _join_snap, real survnet.apply_flags with a recording survnet node):
- ON: LATE / NEWER / RESTART / OWN all PASS, rc 0 (logs/vehstale_on.txt).
- Red REACH_VEHSTALE_V70=off: LATE FAIL (late hm 1000 hid the vehicle and emptied its seat), OWN FAIL (late correction snapped me back to x 50), rc 1.
- Neighbours unchanged: ri_corrloss PASS, g_vsnapchunk PASS.

## #5 brainmiss_v70: a busy host no longer stalls 16 ms and then eats an older AI set
Cause (read): brains._fixlag_take waited up to fixlag_timeout_ms (16) for the previous publish's answers, and on a timeout still called pool.take(), which hands back whatever older set the workers had finished.
Fix (in brains.gd, flag in data/v66/brains.json next to brainfixlag): wait at most fixlag_cap_ms (3); on a timeout take nothing: the soldiers keep the set in hand (Costa 27 Nov: a late brain = the soldier keeps his last order); stats.fixlag_misses counts it, stats.fixlag_wait_us_max records the longest wait.
Gauge tests/v70brainmiss/g_brainmiss.gd (the real _fixlag_take with a stand-in pool that is late on purpose):
- ON: SLOW PASS (set 27 kept, 0 takes, 1 miss, waited 3.1 ms), FAST PASS (finished set 33 taken, no miss), NEXT PASS; rc 0.
- Red REACH_BRAINMISS_V70=off: SLOW FAIL (older set 24 taken, waited 16.1 ms), NEXT FAIL (16.1 ms); rc 1.
- U9 replay determinism with brainmiss ON (real C++ pool, 3 runs at once + 2 load processes, 30 s): PASS, same sha x3, 19 kills, control seed differs (logs/replay_u9_with_brainmiss_on.txt). On a host >3 ms late a miss can by design change the fight (the alternative was an older set + a 16 ms stall): the PC row below counts how often.

## Gates (cloud)
swreg GREEN, gaugecov PASS 0 rows (205 judged), playsafe_gate static: both switches OK with the two lines; without them MISSING (red). Pre-existing on v6, not ours: hitfill_v70 "no reader" in playsafe_gate.

## PC frame row owed (#5, TUE 15 Dec)
Row CRV05-5 BRAINMISS: PC tree v7, desert AIBUDGET 200 soldiers (the existing AIBUDGET-DESERT bat row), 120 s, twice: ON, then REACH_BRAINMISS_V70=off.
Record per arm: frame ms mean/p99/max, brains.stats on_tick_us total, fixlag_wait_us_max, fixlag_timeouts, fixlag_misses (print brains.stats at the end; tests/v70brainmiss header names the keys).
Pass: ON p99 frame <= off p99 frame, ON fixlag_wait_us_max <= ~4000 us, misses/min reported (if misses > ~1/min at 200 soldiers, raise workers or publish_every before deciding; ruling stays ON unless p99 gets worse).
