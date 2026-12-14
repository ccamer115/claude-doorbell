# C1 (refill 13): tracker red list vs e7219965 + REVIEW_STACK v3, 14 Dec 21:55Z (date -u), cloud

Sources (no live tracker export on sync or in project files): RED/in/RED_ITEMS_2026-12-14.md (sections A-D), QUEUE_NEXT/in/PC_RED_ITEMS_cdd5b0f4.md (items 1-7), CRV04/D/OFF_BACKLOG.md (rows still OFF).
Each item was checked in the tree e7219965 + v3 (c17267bb): the data flag value and whether the gauge or fix is in the tree. "Row" ids point to Q14R7/X7/PC_ROWS_TUE_2026-12-15.md (X7) or to the new rows N1-N5 at the bottom of this file.

**Result: no tracker red is still missing a fix diff.** Every code red is fixed in e7219965 or v3. What is left is PC, laptop or Costa rows, and each one now has an exact row. The one new file is the x-netquit gauge (tests only; it was never landed): `C1_netquit_gauge_on_e7219965_v3.diff` applies clean on e7219965+v3. It passes 3/3 clean exits, and its red (red_noclear.patch) crashes 2/2 with exit 134. Logs are in this folder.

## B. Claude 2 items (tracker section B)
| red | fixed where (e7219965 / v3) | row still owed | owner |
|---|---|---|---|
| c2-n1 net v1 squads+hits | landed (R2 CLOSED; NET_CORE pair 8/8) | none (close on R2 proof) | tracker close |
| c2-nfix smoke fixes | landed (NETFIX1-3 + frozenfix) | D2 seat rows (PAIR) | PC+laptop |
| x-netquit host quit crash | landed (crash fixes 1.1b: quit_clear.gd + net/boot.gd) | **N1** (gauge diff here) | PC |
| c2-e1 C++ checkpoint | landed + rescoped (R6) | X7 A3 (DLL pair + sight gate), C1 (AIBUDGET 100/200) | PC |
| c2-n18 n18 ABAB | n18_v70 OFF, dated | X7 L1 (PASS -> ON, FAIL -> removed 16 Dec) | laptop |
| c2-reh LAN rehearsal | R7 cloud rows PASS; n15 = cloud artifact | X7 D1-D7 (PAIR) | PC+laptop |
| c2-banshee Moth fold | lightcap_v70 + zkeepsink_v70 ON in e7219965 | X7 B7 | PC |
| i107 roof missiles | chingunner_v70 in tree | **N2** probe_cg all-PASS | PC |
| i115 tank gunner view | tankfp_v70 ON (Rhino) | **N3** Badger/Cobra still + seat view | PC |
| i118 LAST SEEN overlap | labelfix_v68 ON | none (close) | tracker close |
| i126 HUD polish | not scheduled (no date on the bar) | re-date (not a red) | tracker |
| i132 wall of fire | widefront + 5 more ON in tree | X7 C16 (i132 rows.sh), C1 NEARMISS/FRIENDREACT arms | PC |
| i135 tactical map | tacflyer/tackey/fogdark/heatmap ON | X7 C16 (tacmap shader), E6 tacmapreal | PC |
| i140 storm queue log | stormq_v70 ON | X7 B14 | PC |
| i101 menu won't close | not reproduced (R4) | none (close) | tracker close |
| i109 Crossbow stutter | hoverground_v70 + enginehold_v67 ON | **N4** feel row (optional) | PC |
| i86 Ballista jitter | tiltinterp + tiltcap ON | X7 E11 is FX only; none for jitter (close) | tracker close |
| i71 Seraph landing | bfland_terrain_v66 ON in v3 data | X7 B5 | PC |
| i93 Pelican dark / i94 checker | pelsitepaint folded (removed_flags) + J-84 GLB | X7 B6 | PC |
| i41 Scarab | CLOSED (Costa A 13:33Z) | none | done |
| a-redo6 / a-skn01 | redo6 approved drops; skn01 briefs done (R10) | rim tunnels verdict = **N5**; St2 bind row | Claude1 / PC |
| a-f2 / a-ff / a-dmg | Astra art, can't finish | re-date or cut | COSTA |

## PC_RED_ITEMS_cdd5b0f4 (items 1-7)
| red | fixed where | row still owed | owner |
|---|---|---|---|
| 1 REMOVALS_SPACE_STACK on sync | on sync (CRV04/D/OFF/REMOVALS_SPACE_STACK/on_cdd5b0f4/); space removals in e7219965 | none | done |
| 2 AAR-CLOSE 0 riders | aarexit_v70 in e7219965 | X7 B1 | PC |
| 3 REALFALL both arms | rig only; PC3 fix 307e3b99 (respawnauth rig floor) in tree | X7 B3 | PC |
| 4 sightnative golden crash | sightgate + reach_sight 1.2 in e7219965 | X7 A3 (copy 1.2 DLL), A1 golden | PC |
| 5 Bastion trio on Rim | PC5 in e7219965, bastion x3 ON | X7 B2 | PC |
| 6 Badger R10 glbs | on sync to_claude1/CRV17C/library/BADGER_R10/models/ (5 glbs); badger_r9_v68 ON -> R10 | **N3** | PC |
| 7 craftgunsnd ripped sound | W5 approvedsnd no-rip + gate --tree in v3 | X7 A2 (sound gate), B18 playlog, E8 listen | PC / COSTA |

## OFF backlog rows still OFF in e7219965+v3 (all dated; none lacks a row)
| switch | row | owner |
|---|---|---|
| bound_v64, hitlod_v66 | X7 C1 AIBUDGET, **add arms** `REACH_BOUND_V64=on` and `REACH_HITLOD_V66=on` (needs brainthreads), hit-rig pose ms per tick | PC (then Costa A/B/C for hitlod) |
| n18_v70, poolwarm_v70 | X7 L1, L2 | laptop |
| citylod_v66, destick30_v66 | X7 C5, C6 | PC |
| elephantdrop_v66 | X7 E4 | COSTA |
| geardmg_v67 | X7 B9 | PC |
| packsign_v70 | X7 L3 | PC |
| survadmit_v70 | X7 C2 | PC |
| ffx02 crossbow/r4b/treb_fx/ballista | X7 E1, E2, E3, E11 | COSTA / PC |
| drbc12_v69 | Costa host-check approval (5 sub-switches already ON) | COSTA |
| beetlefit / gravlift | stay OFF by Costa i41 ruling | done |
| removal candidates (attack_land, fire_lanes, flak, flux_charge, orbital_slots) | REMOVE_HELD.md, Costa list | COSTA |

## Tracker sections A, C, D (not code; owner only)
- A (COSTA): a-astraq, a-drb01, n-hitbox, w-pborder, pc-hf01b, x-tan, c1-sq2/sq3, x3-*, b-spirecheck. Need Costa's words; nothing to build.
- C (Claude1 PC lane): c1-edges, c1-fortturret, c1-gscrape, c1-s3fix, pc-lan08, w-lan18, n-rv, w-fps hitch, c1-stall (stallpair in stack; X7 B8), c1-stormfeel, x-cpp-* held (decision), pc-* placeholders, n-dsg. Rows belong to Claude1's runner.
- D (stale): R1 sweep closed 30 of 38 with proof (RED/R1/).

## New exact rows (not in X7)
- **N1 x-netquit (PC, 5 min, no quiet PC needed).** `git apply C1_netquit_gauge_on_e7219965_v3.diff`. Then set the SURVIVAL_JOIN.bat env lines plus `REACH_NET_V67=host` and run 3 times: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/v70netquit/nq.gd`. Want: exit 0 and an `NQ quitting` line each time. Red: `git apply tests/v70netquit/red_noclear.patch` on a scratch copy -> 0xC0000005 (cloud: 134). Undo it with `git apply -R`.
- **N2 i107 (PC).** `--path . -s res://tests/v70chingun/probe_cg.gd` with the real Marine + E2 art. Want: all PASS (cloud: CG-PILOT-pelican PASS, missiles 4; CG-AI-* and vulture fail only for missing art).
- **N3 Badger R10 (PC).** Copy the 5 glbs from library/BADGER_R10/models/ (sha in the badger handback). Run probe_cobra.gd for the seat view with real keys, plus one look at the lock clip (lock 3.0 s). Then the R5 Cobra env-off arm (`REACH_BADGER_R9_V68=off`). Then run i115 `probe_bisoncam.gd` with `TANKCAM_VEH=badger`, and add cobra to the tankfp ids if it passes.
- **N4 i109 feel (PC, optional).** Hover the Crossbow about 2 km out over the Rim and brush the slopes: no climb or bounce. Hold Space on the pad: steady spool.
- **N5 a-redo6 rim tunnels (Claude1).** Name the verdict or drop it from a-redo6. No cloud record exists.
