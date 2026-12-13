# CRV17C S2: wreckdig_v70 + B7 bounce sim landing rehearsal (cloud, 13 Dec ~19:25Z)

Result: it lands clean. On 8d973774 + v3 + main 895bbfae + N1 + N1b, wreckdig (24 edits + 4 files) and both B7 diffs apply with fuzz 0 and no conflicts, and give 0 parse errors. The wreckdig gauge passes ON and its red passes on all 12 craft types. Gates: APPLY / PARSE (0 bad of 245) / OPCLASH / ENVGATE / PLAYSAFE (59 switches GREEN) all PASS. PSGEN PASS (60 switches).
- NAMES is RED on a single doc name (REACH_N18_V70, in the O3 field guide), which has nothing to do with S2.
- N1b was not in the folder yet, so my M8 drivewall2 package stood in for it (ec95c482). If the real N1b differs, re-run only the apply step.

**PC runner: read PC_CHECKLIST_land-wreckdig-1_land-wreckbounce-1.md.** It has the exact commands and the exact expected lines and numbers for every craft.

Files:
- S2_wreckdig_B7_on_v3_main_N1_N1b.diff (route A, one diff, sha 14e83234)
- PLAY_SAFE_S2.bat (N1 bat + REACH_DRIVEWALL2_V70=off + REACH_WRECKDIG_V70=off)
- PLAY_SAFE_S2_add2_vs_N1.diff
- FINAL_PASS.txt
- logs/: apply, wreckdig check/apply, b7 apply, parse, per-id gauge logs, wd_table.txt, stack_S2.txt, final/

Notes:
- Do not delete fps/v66/crash/mgr.gd.allv67.bak (tracked). Route B's tool adds mgr.gd.wreckdig_v70.bak; do not commit that one.
- Cloud numbers come from the gauge's box model and forced hard ground, so they should match the PC exactly. Real sand, real art, and the look row are owed on the PC/laptop.
