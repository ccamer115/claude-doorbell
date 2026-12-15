# REVIEW_STACK v7e on v7d_cut (PC main 40c89b29 + v7d 76c7ad88). Claude2 cloud, stack thread, 15 Dec 2026. Fiction: a video game.
Frozen at ~08:33Z. Later arrivals wait in REVIEW_STACK/v7f_QUEUE.md (28 entries at 09:30Z).
Bat: PLAY_SAFE_40c89b29_v7e.bat = v7d bat (f4727b09) + 6 off lines: SEATHELP, STORMSPACE, SYSTICK, TUNEBAKE, DATALITS, VEHHITAUTH. LAN pair: lan/SAFE_HOST.bat + lan/SAFE_JOIN.bat (lansafe.py write from that bat; same set lines as V5/v7e_pair).

## Order (each = one commit on /root/rf branch rv7e)
1. Q3 seathelp_v70 ON + S6 stormspace_v70 ON (Q3_M4ITEMS/seathelp_on_n7.diff 848fdfb3, S6_STORMQUEUE/stormspace_on_q3.diff 1d034d18). swreg: 2 new entries added by key. Byte-identical to REBASE_40c89b29_SURV/on_v7d/q3_s6_on_v7d.diff (checked file by file).
2. P2 verdicts (C2O4 patches_main 0011, git am clean).
3. N36 systick_v70 ON (C2O4 patches_main 0012). swreg entry by key; envgate_names rebuilt instead of patched; godhook baseline conflict: took 0012's rows (systick split moves demo/director bodies into _physics_off_v70/_step_off_v70 + ON lists). 0013 (rebase fixes) NOT applied: every fix in it is already in v7d (joinerai net_world, U5 world split, farmarine/spacetick SwRead, warnscan, envgate names). armcheck PASS (0 drift).
4. WEAK4 A1 tunebake_v70 ON (tunebake_v70_on_40c89b29_S3_red40c.diff). Stacker fixes: play_env.json path tools/v70/batenv -> data/v70 (N34 lanmenu moved it in v7d) in tunebake.py and the gauge; noheights entries re-baked: only the guard md5 of data/v58/split.json moved (v7d), both tables identical. @heights entries are the PC's C27 row.
5. P5B lansafe (lansafe_on_40c89b29.diff) + R7 playsafe_gate --lan (playsafe_lan_on_P5B_on_C2main.diff). Clean.
6. N11 datalits_v70 batch 1 (N11_on_v7c.diff) + N11_B2 batch 2 (a5286598). Hand merges: director.gd (the 2 reads go into BOTH systick arms: _step_off_v70 and _d70_reap/_d70_shot_events; armcheck caught the ON arm first), world.gd (q_max / inputs_per_tick into N30's _host_tick_body), rifle.gd (recoil_after() into N30's _shot_kick()). Gauge PARITY now expects 2 call sites for the 2 director keys (one per systick arm).
7. WEAK4 P3 tickloads (8de1e390): clean, TICKLOAD-SCAN 0 sites on v7e.
8. Docs regen (swdoc, hdr, swman with 6 new pc rows, envgate build, covmap).
9. U7 exportmeta (U7_exportmeta_on_v7d.diff) + VEHHITAUTH vehhitauth_v70 ON (a540a43a; swreg by key).
10. Gate fixes (below), envgate names rebuilt.

## Not taken
- WEAK4 A2 stepphases_v70: superseded by N36 systick (both make director.step an ordered list; owner agreed 08:19Z, SUPERSEDED.md in its folder). Nothing deleted: it never landed.

## Deleted or replaced code (each with its reason)
- fps/v70/seathelp/seathelp.gd, stormspace/stormspace.gd, vehhitauth/vehhitauth.gd on() bodies: the hand-written env/data reader is replaced by SwReadV70.flag(name, PATH, false, true, env). Reason: SWCOPY gate RED (new reader copies); same rule (env on/1/true, off/0/false, then data flags, else false), data parsed once. Gauges re-run GREEN with reds failing.
- fps/v70/tunebake/tunebake.gd on() body: same swap, kept its _v cache.
- fps/v67/survival/surv.gd 2x load("res://fps/v70/stormspace/stormspace.gd"): now PerfLoadV70.ld(...). Reason: TICKLINT RED (per-tick load()).
- swreg: REACH_TUNEBAKE_CONTROL moved from switches to controls (it is a red arm, never set in the game). Reason: SWREG RED.
- tests/v70systick/systick_ab.sh last line `[ $bad = 0 ]` -> `exit $(( bad > 0 ))`: same status, explicit exit (TESTSKIP TAILEXIT).
- tests/v70stormspace/g_stormspace.gd: 3 unused locals and 1 unused param prefixed with _ (WARNSCAN).
- tools/v70/godhook/baseline.tsv: combat.gd tick hooks 14->15 (P3 PerfLoad name), soldier.gd tick 97/19 -> 98/20 (N11_B2 shield_recharge), director _step_off_v70 141/68 -> 143/70 (N11 reads, mirrored in the ON arm). No new lane. Reason written in the file.
- Opt-outs (TESTSKIP-OK with reasons): tests/v70ff1/ff1_gauge.gd quit(0) (P2 kept the exit code by design), tests/v70lansafe/ls_pair.sh final exit 0 (every FAIL exits 1 above it).

## Gauges (ON PASS, red FAIL, seen in this tree)
seathelp GREEN (red SH1/SH4 FAIL) · stormspace GREEN (red SS1/2/4 FAIL) · systick A/B ORDER/STATE/USED PASS; red move = ORDER FAIL, red off = USED FAIL · tunebake bare/play PASS with .r16 hidden; control=off SOURCE FAIL, noguard SAME+GUARD FAIL · datalits GREEN, red arm FAIL (10) · vehhitauth GREEN, red 4 rows FAIL · TICKLOAD-SCAN 0 sites · lansafe v7e pair GREEN (574 settings), old R7 pair RED (10 problems) · armcheck PASS, selftest planted red FAIL.

## PC rows owed (new in v7e; full criteria in QUEUE_NEXT/R5/G22_PASS_CRITERIA.md)
- C27 TUNEBAKE: `tunebake.py write <godot console exe>` on the PC tree, commit 2 data files; boot log "baked:play@heights".
- C-SYSTICK: systick_ab.sh <godot> play + AIBUDGET 100 soldiers, ON frame mean <= OFF +2 %.
- datalits: golden 6/6 on the PC (every value equals the old literal).
- seathelp: by eye, seat toast second line. stormspace: one survival run past 15:25 (waves one slot apart).
- vehhitauth: LAN pair, joiner shoots a host Warthog on foot (<= 16, Rifle) and from a seat (<= 90).
- LAN pair: N4 rehearsal with lan/SAFE_HOST + lan/SAFE_JOIN (J60 HOST/HITCH rows are PC-only).
