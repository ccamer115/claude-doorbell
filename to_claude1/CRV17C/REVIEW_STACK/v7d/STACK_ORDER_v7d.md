# REVIEW_STACK v7d on PC main 40c89b29 (15 Dec ~08:20Z, cloud). Fiction: a video game.
Diff: REVIEW_STACK_v7d_on_40c89b29.diff (76c7ad88, 258 files, +16,378 -947). Bat: PLAY_SAFE_40c89b29_v7d.bat (f4727b09, 563 set lines, CRLF).
Base: PC main 40c89b29 = 11273cdc + MAIN_11273cdc_to_40c89b29.diff.gz (v7c.1 + norev + golden RR-V7B-V7C + PC-only farmarine/spacetick/joltab).
Clean apply: git archive 40c89b29 + this diff == v7d tree (only CR differs on 9 .bat files: the new .gitattributes makes git archive/checkout write CRLF; text identical).
Also 11273cdc + MAIN diff + this diff == v7d tree.
Every new switch is ON in data, has a PLAY_SAFE off line, a gauge seen PASS and its red seen FAIL (owner + here where marked "here").

## Items, in fold order
1. L3 tier stub fix (9a4db432, tests only).
2. L4 verstamp_v70 ON (8bd369d0): build id + V70 line in the recorder OPEN line (merged with the crashtrail arm). export_presets file/product version 58 -> 70. here: on PASS / off FAIL 2.
3. L7 offaudit gate + off_reasons (867f9682).
4. I4 dropoff_v70 + shellfeel_v70 ON (f6aa42b7). here: run.sh GREEN, reds fail.
5. J8 survcapdata_v70 ON (d2e36c73). here: GREEN, red fail 2.
6. J4 v70 tier strict verdict + respath gate (787d3bab). K1 tier stubs (tests only; overlaps with L3 kept as L3). K2 5 missing preloads (tests only).
7. M1 + N1 switch manual (swman), docs/v70_pc_rows.tsv (+30 v7d rows, seeded then kept), buyold gauge (already in v7c.1/40c89b29).
8. I6 orbital designator v2 + real-art bind slot under orbitalopen_v70 (75237562). here: OART 3/3, red nobind FAILS A2; strike --arm=open PASS.
9. N6 dupkeys declare (in 40c89b29) + v7d declares values.far_m (netinterest vs rockfar) and near_m (+netinterest).
10. M7 netinterest_v70 ON (d3111063). here: gauge GREEN, env off RED; netpair run_all GREEN.
11. M6 hostbye_v70 + exitlift_v70 ON. here (real ENet pairs): exitlift ON PASS / off FAIL EP-PILOT-RIDER. hostbye: off alone still PASSES because autorejoin_v70 (J12, on main) sends the same bye; both off FAIL. Red written in that form. Retiring one of the two byes = Costa's call (in FF3 handback).
12. N10 savehard_v70 ON (49324841). here: PASS 0 / off FAIL 6.
13. M4 firsthelp_v70 ON (89a799bb). here: run.sh GREEN.
14. N33 fxbuf_v70 ON (de1a3cfb). here: PASS (stub game gained `paused`, was a SCRIPT ERROR) / off FAIL 2.
15. N31 envgate_v70 ON (cde2880c): new first autoload EnvGateV70 in project.godot; data/v70/envgate_names.json rebuilt for the v7d bat (1,684 names). here: PASS / off FAIL 3; envgate gate GREEN.
16. O2 playerid, rings, pumpbudget, blastlos, loglevel ON + nativestamp v3 + 5 tier rows. here: all 5 on rc 0 / off rc 1.
17. N34 lanmenu_v70 ON (c436050c). MOVE (not a delete): tools/v70/batenv/play_env.json -> data/v70/play_env.json, content identical (tools/ is not exported; the menu needs it at run time); batenv.py reads the new path.
18. N35 netdoor refactor (ceb9748e, no switch) + netdoor gate; v7d: joinerai.gd (on main) also goes through NetBoot.host_world().
19. N32 aihot_v70 ON (d24e82a7). aihot_ab.sh now exits with its verdict (testskip).
20. N12 claimtime_v70 ON (7cb0bd9f). O3 N21-N28 (15f414ea): hellobuild, growcap2, simdrift, skinstamp ON; gates deadscope orphans + tunedup; wavesane --strict.
21. O5 beaconbind_v70 ON (cc0903f5) + trustdoc gate (docs/v70_architecture.md 3a) + testhyg; swreg owner check (data/v70/swreg_owner_debt.json).
22. N7 WMPAIR ghoststep_v70 + ghostshake_v70 ON (f14cb0d2): joiner wave-mortar shells now step and burst.
23. O5FF3 N45 skinjob_v70 ON + N48 bigtext (tier row merged after the J4 rows).
24. N30 parts 1-3 U5 splits (9b693004, 6c08a26c, 9c3f1e95; no switch). Part 2 keeps the old slide-scale static unused (delete list for Costa).
25. WARNSCAN_40C (test files on main), N4 rehearsal tests (0a036c62), Q4 artready gate (582cb43f), P3 swreg owners (owner field only; P3 replaces 36 O5 guesses).
26. S3 walk_in PerfLoad (8dd8c430) + RED40C norev gauge/red in swreg (gaugecov GREEN).
27. P4 .gitattributes: *.bat / *.cmd eol=crlf.

## Stacker edits (mechanical, no behaviour change unless said)
- terrain.gdshader + terrain_skin.gdshader vertex(): the is_patch branch comes first, then the flyinfog morph (skinstamp N26 was cut before flyinfog). Before, terrain.gdshader morphed baked patch vertices (wrong: their UV2 is not a grid level). skinstamp SK2 (vertex stages identical) PASS. Flyinfog's own render gauge = PC row (needs a renderer).
- ticklint: 9 per-tick load() -> PerfLoadV70.ld / preload const (surv x3, world x2, terrain_view, flyin, strike node, fps3drec x2, millipede_drive).
- warnscan: 14 new warnings fixed (test renames tr/floor/exp/demo, redundant awaits, Array() ternaries, shellfeel unused param _sol).
- u5scan: world._capture's deathsync record moved into _rec_remote() (16 -> 13 lines).
- camcast stub declared landed/flight_state twice (L3 + K1): kept L3's. ep_pair rider_free guard (pilotlost.rider_free left in v7c).
- Baselines with reasons: swcopy +22 reader copies (move to SwReadV70.flag later), godhook demo._physics_process 63/18 -> 65/20 (savehard hooks), deadcode KEEP crash_trylock/log_tail (called from client/), aihot reset_stats (unused; delete needs Costa OK), KEEP_FILES goldenengine.gd (golden runner mirrors it in Python), testskip opt-outs ep_pair.sh exit 0 and walk_m4 M4_REQONLY.
- override.cfg (warnscan scratch) was committed by mistake in the rebase commit and removed again: not in the diff.

## Deleted files / code
- None. One move: play_env.json (item 17).

## Not in v7d (next: v7e)
Q3 seathelp, S6 stormspace, P2 verdicts + N36 systick (C2O4 rebase), P5B LAN SAFE_HOST/SAFE_JOIN, WEAK4 tunebake, R4 rig. Waiting for Costa: L1/M3/K5 fold batches B01-B06.

## PC rows owed (new in v7d)
verstamp version line on a packed build; I4 dropoff/shellfeel (PC_ROW_I4); survcapdata (PC_ROW_SURVCAPDATA); I6 real designator art; M7-SOAK; M6 quitlobby/pilotdeath on two machines; savehard settings round trip; firsthelp (PC_ROW_FIRSTHELP); fxbuf firefight frame A/B; envgate exported build; O2 tier rows with art; aihot AIBUDGET A/B; N12/O3 rows (handbacks); beaconbind LAN; ghoststep pair with art (PC_ROW_GHOST); skinjob capture timing; flyinfog render after the shader order change; Jolt 7.1 (from v7c, running); 14 cloud-art tier rows (K1 list) on the full-art PC tree; nativestamp with the PC DLLs; tunebake write (when v7e lands).
