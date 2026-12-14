# R2D error-log sweep on main fec5a422 (cloud) -- DONE, 1 real error fixed, everything else is cloud-missing-art
finished_utc: 14:06Z 14 Dec (date -u), machine: cloud
Tree: main fec5a422 + cloud stand-ins + J-42 (rockpal ON). Run: tests/v70errsweep/run.sh (SURVIVAL_JOIN.bat env, net/fly-in/drop-in/base drop off, v66_desert_play_medium row env), 600 s of play with no input, soldiers 20-29, fps 24-106 on the cloud CPU.

## Result (measured)
1,134 error groups: 1,103 match missing-asset patterns; 31 'code' groups, and 30 of those trace to missing cloud art:
- rifle.gd:96 / :298 (49,530 / 35,200 lines): viewmodel + muzzle_light nil because the rifle glb isn't in the cloud.
- fx_binding_reference.gd:16 (8,532): n07_b8 FX glbs not in git (only .import tracked), so imported() returns null. Astra file copied unedited, left alone.
- arms_v58:345, vehicle_v58:197, dropship/rover/fortturret/pelsite/ship_pilot instantiate null, firstshot/dropship "Model vanished": missing glbs.
- loader.gd:69 + terrain_view.gd:85-95: splat0/1_4m.png not in the cloud.
- BRAINTHREADS (no .so in the cloud), FriendPack raw_bundle.pck: cloud only.
- Known/intended warnings: RINGCOVER/RINGSTRIP "not baked on the PC yet", APPROVEDSND shot/hit/nuke silent (waits on Costa's sound picks).
REAL (would also fire on the PC): npc60_perf_v58.gd:50 get_meta('npc60_grid') with no meta logs an engine ERROR on the first call of every fight, because the has_meta guard only ran when perf_v61 was on (it is off in data).

## Fix (no switch, result unchanged)
r2d_npc60_has_meta_on_main_fec5a422.diff (sha256 2e4d9ac0, 1 file, 1 line): has_meta guard on every path. Same result (no meta -> null).
Check: 90 s sweep after the fix: npc60 errors 0; before (red = unfixed tree): 1.
Only 1 real error found, so there is no top 5 to fix.

## Limits / PC owed
Nil-art errors abort render_frame/tick early, so code after line 96/298 never ran in the cloud: errors there would be hidden. PC owed: the same 10-min sweep with real art (run.sh needs bash; or play the SURVIVAL_JOIN.bat row and grep the log with classify.py). Survival wave stayed <null> in this env (no waves started), so wave code isn't covered here either.
Files: HANDBACK.md, the diff, run.sh/sweep.gd/classify.py, SWEEP_600s_fec5a422_summary.txt, groups json.
