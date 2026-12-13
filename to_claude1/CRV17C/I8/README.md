# CRV17C I8: laptop joiner memory proxy, whole stack ON vs OFF

**Result: the whole stack adds no measurable memory. The joiner's peak RSS is 970,192 kB with everything ON and 970,204 kB with everything OFF, so the difference is -12 kB. No patch comes near the 100 MB flag.**

## Run (measured in the cloud, 13 Dec ~18:00Z)
- **Tree:** 8d973774 + the I5 whole stack + this thread's patches (all cherry-picked clean). This has the same content as I5 v3, which I checked includes every patch from this thread. The parse check on the 10 added commits' .gd files found 0 bad.
- **Pair:** the real 2-process LAN pair from CRV17B 16 (`tests/v70netpair/c2_pair.sh`): host + headless joiner on 127.0.0.1, the SURVIVAL_JOIN.bat env, the survival desert row. It runs Dragonfly targeting, an Elephant buy and deploy, and turrets, for about 2.5 min a run.
- **ON:** data defaults. **OFF:** every V70/CRV17C switch the stack reads, set to off by env (43 switches, listed in off_env.txt).
- **Memory:** sampled from /proc/<pid>/status every 2 s. VmHWM is the peak resident set.

| process | ON peak RSS | OFF peak RSS | ON - OFF |
|---|---|---|---|
| joiner | 970,192 kB | 970,204 kB | -12 kB |
| host | 845,636 kB | 846,240 kB | -0.6 MB |

**Pair rows:**
- ON: TARGET PASS (Dragonfly aims 0 m from the joiner), VSTATE PASS.
- OFF: both FAIL, as their reds should.
- AATGT SKIP in both, because the cloud host has no base turrets, as noted in CRV17B 16.
- The rows are in pair_on_rows.txt and pair_off_rows.txt.

**Errors:** host 5,183 ON vs 5,163 OFF; joiner 10,590 ON vs 10,991 OFF. These are the same cloud no-art lines in both runs, top lines "'position' on Nil" and "'light_energy' on Nil", because the art files are absent here. The stack adds none. Net resync/correction lines: 1 vs 1 on the host and 0 vs 0 on the joiner.

## Limits (say before trusting the absolute numbers)
- The cloud tree has no art: models and sounds fail to load. So about 0.97 GB is less than the laptop's real joiner footprint. The ON-OFF delta is the useful number here, and it is about 0. The patches are code, caps and caches, and the bigger caches are capped (reapcap trims logs).
- This is a 2.5-minute pair run, not a 10-minute soak. I7 owns the soak and the RSS-over-time question. A leak that shows only after minutes would be I7's to see.
- A laptop row would be: the same pair, joiner on the laptop, Task Manager peak working set ON vs OFF (PLAY_SAFE off lines).

## Also found while doing this
- I5's first whole-stack diff had left out every *.patch file from this thread. I reported it at ~17:50Z; v3 now includes them all (checked by name).

## Files
README.md, pair_on_rows.txt, pair_off_rows.txt, rss_samples_tail.txt, off_env.txt, MISSING_FROM_I5_STACK_C2thread_patches.diff (superseded by I5 v3; kept for reference), SHA256.txt.
