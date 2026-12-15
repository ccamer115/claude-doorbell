# v7f HANDOFF_STOP (hard stop 15 Dec 11:20Z, 98% weekly usage)

Status: **v7f is built and frozen, but NOT cut.** Gates, tier, golden, playsafe --lan and the clean-apply test have not been run on the frozen head. Nothing is pushed.

## Where it is
- Cloud tree /root/rf, branch rv7f, HEAD 6b5f3acb7, on tag v7e_cut. Lost if the container recycles, so the diffs below are the durable copy.
- WIP_v7f_on_v7e_UNCUT.diff (sha256 b4505ea4...): 247 files, +10308/-259, applies on the v7e cut.
- WIP_v7e_v7f_on_40c89b29_UNCUT.diff (sha256 2a9a1a8a...): v7e and v7f combined, on PC main 40c89b29.
- PLAY_SAFE_40c89b29_v7f.bat (sha256 9c6d3686...): the v7e bat plus 25 new off lines.

## What went in (25 new switches, all ON)
viewgate, killwarm, chatrole, firstspread, contactcap, relkeep, tac3d (plus tacmapreal_v69 ON), onevel, setprint, portbusy, cfgsafe, byeonce, flyineta, flipstride, riderback, deathskeep, lobbylost, crowdpass, holdclaim, hotload, readdef, motionfuse, hitnative, tilesig, boltpool.

Tests only: AA1 recorder, AA2 cold-sweep, U6 gate table, V6 regnet, U5 tierhonesty, JOLT71_PC, K4_CT3 crashsym NOTRUN, BB4 SPLIT probe.

Docs are regenerated: swdoc, hdr, swman (+23 hand PC rows in docs/v70_pc_rows.tsv), envgate and covmap.

## Gauges seen
Each of these passed ON and failed with its red:
- chatrole, relkeep, netred2
- contactcap (ON 10.2 m/s, off 563)
- tac3d, onevel, LANCE-TURN, setprint, portbusy
- cfgsafe (bad 0, red 7), byeonce, flyineta, flipstride (red bad 2)
- regnet R1, R2, R4 and R5 GREEN
- holdclaim, readdef, hotload, motionfuse
- drawpass (600 identical frames; red differs on 600)
- X6 lobbylost and riderback rerun GREEN
- tilesig (red bad 2), boltpool (2 reds fail)
- crashsym (NOTRUN on a plain bin)

Open:
- **hitnative:** fails on the stack rig with 0 shots, because the rig has no nav, real heights or soldier glbs. The owner saw HIT-SAME pass on their rig, and the C++ thread agreed it can ship as "owner rig + PC rows HN1-HN3".
- **regnet R3 RED:** lanoff says sightnative_v68 has no reason. That is pending PC_ROW_SIGHTNATIVE_LAN; the owner is the X4 thread.
- **S5 firstspread red:** cannot bite in the cloud because the Pelican skin png is missing, so it is rig-limited.

Code changes made while stacking:
- The relkeep and session pump were hand-merged with N18 pumpbudget.
- ci/verify.sh: the --gates, --regnet and --v70 blocks were hand-merged.
- squad_v58 and perfmon conflicts: kept ours (PerfLoadV70.ld).
- tests/v70hotload/scan_hot.py now counts PerfLoadV70.ld sites.
- 12 new on() readers were moved to SwReadV70.
- 3 controls were moved to "controls".

## Not taken (go to v7g)
- **CC1 flipscan:** a duplicate of Y3 flipstride, which is already in v7f and does the same flip-scan stride in flip.gd.
- AA3 flipfast/launchstagger, CC6 netbw tests (they need BB2), BB2, X2 fuzz, AA6 probe and N3 standin v2.

## Rig changes (gitignored, both /root/rf and /root/r40b unless noted)
- W2 placeholder air pad glb.
- reach_sight 1.2 .so.
- Stand-in assets/candidates/astra/n06_a4/grenade_plasma.glb, a copy of ph_gun_plasma_pistol.glb. Without it foefire_v58:339 logs SCRIPT ERRORs and the drawpass gauge turns RED.
- /root/rf only: reach_soldier 0.7 .so (K4_CT3).

## Next steps to cut (for whoever picks it up)
1. Gates: `BAT=<v7f bat> SKIPIMP=1 ERRSMOKE=1 re_gates.sh /root/rf <log>`, then ci/v70_gates.py with VERIFY_PLAY_SAFE_BAT.
2. Tier.
3. Golden vs /root/r40b. Re-dump the base first, because its rig changed.
4. lansafe write, then playsafe_gate --lan.
5. Clean-apply test.
6. STACK_ORDER_v7f.md and GATES_v7f.md, then SHA256, then hand to the doorbell.

Demo-critical: medium. v7f carries LAN fixes (relkeep, lobbylost, riderback, byeonce, portbusy) and perf work (tilesig, boltpool, crowdpass, flipstride), but v7e is a complete cut that G22 can use as it is.
