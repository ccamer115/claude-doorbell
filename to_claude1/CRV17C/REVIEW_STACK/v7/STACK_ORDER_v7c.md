# REVIEW_STACK v7c: stack order (on PC main 11273cdc + v6 + v7a + v7b)

v7c diff: REVIEW_STACK_v7c_on_11273cdc_v6_v7a_v7b.diff (sha256 f7195b1b..., 309 files). Combined v6+v7a+v7b+v7c on plain 11273cdc:
REVIEW_STACK_v6v7c_on_11273cdc.diff (sha256 a9510084..., 602 files). Bat: PLAY_SAFE_11273cdc_v7c.bat (0dc2c56b, 533 set lines = v7b bat + one off line per new switch).
The v7b bat PLAY_SAFE_11273cdc_v7.bat stays frozen at 36214d2c.
Clean apply test (15 Dec ~05:40Z): on a plain 11273cdc export, the v6 -> v7a -> v7b -> v7c chain and the combined diff both apply rc 0 and match the stack HEAD byte for byte.

## Files deleted in v7c
- None. Code removed inside a file: pilotlost_v70 rider_free() (added in v7b, never on main). The owner dropped it in PAIRS: vehsweep_exit_v66 already covers a rider's exit, and rider_free would have let a rider out in space.

## Order (each ON in data with a PLAY_SAFE off line; gauge PASS ON, red FAIL, here unless noted)
1. wavevar_v70 (H1 8ff527b2): Bombardier/Millipede rows in the fixed waves. surv.gd preload context reduced (bombroof line). Its per-tick load moved to PerfLoad (ticklint).
2. crashtrail_v70 (Gemini 10, 0b0c5d89): native crash guard, reach_soldier 0.5, reach_ai cell_key fix.
3. joinerai_v70 (Gemini 6, 6a4caa24): joiners in the worker brains' store, UNSC rounds pass UNSC joiners, a seated joiner is seen through his hull. LAN pair ON 3/3, red 3/3 FAIL.
   DLLs: reach_soldier built from crashtrail + I6 together (I10_CRASHTRAIL/dll_with_I6_joinerai/: win debug 9715a2c8, win release e3287448, linux c6b76ad4).
   native/NATIVE_STAMP.json and bin/DLL_SHA256.txt name that set. The PC must swap DLLs before any native row. The DLLs themselves are not in the diff.
4. survceilfloor_v70 (survceil MED, eb8caae9): the ceiling never holds a ship while the Amalgam side is under one load.
5. flyinfog_v70 (23268031; Costa 01:59Z fog 5 km out, "Minecraft chunks"). ON 4/4 here. Off red: bites in the owner's rig (SEE5KM + POPS FAIL). Here it passes, because this rig has no ground textures. PC row C22 decides.
6. bgnodraw_v70 (loadfinish MED, b276d211).
7. lanonecard_v70 (lanpick MED, 1e3c3508 + entry): host binds lanpick's one card again; 127.0.0.1 pair codes map to the bound card.
   NOTE: the J3 linkrefuse owner chose NOT to build "bind one card" (says it reverses lanpick's risk-1 fix and breaks 127.0.0.1 joins). Here all LAN pairs (crewpair, proxyrig, joinerai, hostgone, peerkey, autorejoin) passed with lanonecard ON. Flagged for the PC LAN row.
8. longrun_v70 + fixedgun_v70 (Gemini 9, dab1b5ce + 2c1a677c).
9. JOLT71: joltbody_v70 + goldenengine_v70 (dd7a3e01) + JB-COST interleave/SKIP fix (36ffcae6). In the Jolt copy here JB-COST SKIPs (rest of tick ~8.7 ms, over 2 ms) and the other rows PASS. Red: JB-STATIC fails.
10. H4 flight-feel tests (7ab15387, tests only): the Moth flies; mothentry arm PASS, red noz FAILs.
11. soldraw_v70 (Gemini 4, 33bb1c34) and drawadmit_v70 (I1, fbe6a563). survadmit.gd hand-merged: survceilfloor's floor guards both ceiling checks (survceil.over and the total ceiling); drawadmit's draw-budget hold is kept as its owner wrote it.
12. Gemini PAIRS (118a7494): crewseat LAN board fix (host-driven Warthog, both ways), deathsync_v70 ON, pilotlost rider exit dropped. crewpair ON PASS both modes, off FAIL 5; pilotpair crash ON PASS, dsoff/off FAIL.
13. swread_v70 (J2+J6, 48fa1676): one shared switch reader; net/save guards fail closed. Red via -- off.
14. hotalloc_v70 (J11, 455fb859) + perfmon_v70 (J10, 4b4682d3). New gate ticklint.
15. Bastion G21b (11abf20a): bastview, bastgunner, bastramps, bastionr6. Seat gauges PASS, offs FAIL; R6 art is gitignored (assets/v70/bastion_r6/Bastion_LOD0.glb ba10d715), greybox without it.
16. hostgone_v70 (I5, 675c1d46): the joiner keeps "the host closed the game". Pair ON PASS, off FAIL.
17. J9 brainmisstick, profilepin, seedlog (d5049f3b). Laptop bats need set "REACH_SURVIVAL_PROFILE=laptop".
18. proxyrig_v70 (Gemini 7, 0dfd9435) + FARHEAD art check (a8d10a73). On this rig FARHEAD SKIPs: the stand-in soldier art draws the head 0.2 m up. NEAR, HM and FARMOVE PASS; the off red fails HM.
19. Refill 20 J1 peerkey (be889b47), J3 linkrefuse (95fce360), J12 autorejoin (20af1e52). lanbind.gd header merged by hdr write.
20. K3 gates deadfiles/swcopy/godhook (09f1189d). Baselines rewritten on v7c with these reasons:
    - 7 new reader copies (perfmon, profilepin, proxyrig, seedlog, soldraw, survceilfloor, wavevar) should move to SwReadV70.flag in v7d.
    - goldenengine.gd reads as DEAD (python reads the data file).
    - director.step +2 hooks/lines; surv _physics_process +1 (wavevar).
21. Stacker gate fixes (mechanical, no behaviour change): unused params underscored, wavevar tr->trn, Bastion/session per-tick loads via PerfLoad, testskip exits and SKIP counts, swreg red format for joltbody and goldenengine.

## Not in v7c (next: v7d)
L3 test stub fix (9a4db432), L4 verstamp (8bd369d0), L7 offaudit (867f9682), I4 dropoff + shellfeel (f6aa42b7) + J8 survcapdata (d2e36c73).

## PC rows owed (new in v7c; v7a/v7b rows in STACK_ORDER_v7b)
DLL swap (crashtrail+I6 set) before native rows; CT1-CT4 crashtrail; G6 joinerai host/joiner frame + DLL; G7 proxyrig frame; C22 FLYINFOG_AB;
WAVEVAR PC row + LAN pair; SURVCEILFLOOR row; BGNODRAW row; lanonecard LAN row; longrun 4 rows; fixedgun rows; JOLT71 PC_ROW_JOLT71 (7.1);
H4 RUN_FLIGHTFEEL (59 rows); C20 soldier cap (two versions exist: GEMINI4/SOLDIERCAP_AB.bat and I1 C20_SOLDIERCAP_V2.bat; I1's -Apply is the only unlock to 200) + C20b crowd look;
C24 HOTALLOC frame; C25 PERFMON look; BASTION PC rows; P-CS crewseat 2-machine; G2-PC pilotlost/deathsync; hostgone 2-machine; peerkey/linkrefuse/autorejoin LAN.
K4 (next) packs these into one unattended .bat.
