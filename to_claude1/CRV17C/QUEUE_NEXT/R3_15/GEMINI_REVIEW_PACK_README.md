# Gemini code review pack: Project Reach V70 switches, PC main cdd5b0f4 (+ refresh stack)
Version 2, 20:16Z 14 Dec (date -u). v1 (14:09Z, on fec5a422) is kept beside this file. Fiction: a video game (Godot 4.7.2, GDScript). Built from the CRV17C STATUS/HANDBACK files written since 14:09Z and RED/in/MAIN_cdd5b0f4/README. Nothing was re-measured for this page.

## How to read the code (unchanged from v1)
- Every V70 change is a switch: a flag in data, code in fps/v70/<name>/, and REACH_<NAME>_V70=off; off means the old code runs exactly. Each switch has its own gauge and a red that FAILs with it off.
- Costa's rule since 14:07Z: nothing ships OFF. An OFF switch needs a reason plus a dated PC row, or it is removed.
- **Trap for reviewers:** V58-family loaders (fps/v58/loader.gd, sim/v58/loader_sim.gd) read a MISSING flag as ON. A flag-only removal can turn code on.

## A. What main is now
- **cdd5b0f4** = fec5a422 + FOLD1 (33 folded, 5cd924e9) + FOLD2 (b331d28c) + FOLD3 (a79ae006) + REVIEW_STACK items + attack_jump_v53 removal.
- All gates green: golden 6/6, swreg, dupkeys, flagdoc, rmflag, playsafe (181 switches), perfload scan.
- Held OFF on cdd5b0f4:
  - sightnative_v68: crashes soldier_trace, because bin/ has the OLD reach_sight DLL, not CRV17B 1.1.
  - Bastion x3: g_bastion N2_path_deckA + D1b_seat_clear FAIL on the PC Rim heights.
- **Refresh stack on top** (REVIEW_STACK/INTEGRATION_cdd5b0f4.md): one diff REFRESH_ON_cdd5b0f4_integration2 (1c45237e, 346 files, 23 commits).
  - Goldens base vs stack: only boot_world moves (55 fields), from survpool6_v70 (Costa 18:08Z yes).
  - One conflict is not applied: REMOVALS 02 attack_land_v54.

## B. Review focus (HIGH risk first)
| area | what landed / pending | where | risk |
|---|---|---|---|
| LAN host authority | U3 audit: 30 host handlers tabled, 10 gaps closed ON (rosteronly hellorate orderrate viewcap vfirecheck vhitbudget vboombudget geardead strikepay inputclamp) + squadowner_v70 | Q14R5/U3 | HIGH: unchecked packet fields |
| Malformed packets | R2E fuzz: 2,000 packets host + joiner, no crash; red = unchecked index in survnet | QUEUE_NEXT/R2E | HIGH |
| Rejoin / seats | ff3mfix carry_by_name + carry_marines (Q6, R2F); U4 seat race 10/10 + real ENet 6/6, c12safe_v70 | QUEUE_NEXT/Q6, R2F; Q14R5/U4 | HIGH |
| Respawn auth | CRV04 A rig fix (307e3b99). PC REALFALL still FAILs (joiner put back at (749,0,5)) | CRV04/A, Q14R5/PC3 | MED |
| Memory | growcap_v70 (15 caps); R2H: +38 MB/min in ENDLESS, needs Titan Beetles, OPEN | Q14R4/T2, QUEUE_NEXT/R2H | MED |
| Flight / crash | stallpair (Trebuchet 150/40, Ballista 180/40), scrapecrash, gearlow, fallguard, spawnslide | QUEUE_NEXT/Q20, Q28, FALLGUARD; Q14R5/U1 | MED |
| World | rockpal ON (boot_world -34 rock MMIs, intended); rockall ON; #95 wreck bay ON | FF2/rockcell2/J42; CRV04/D/OFF | LOW |
| Cleanup | 18 dead symbols removed (R3_1), warnings 0 (V8), test-skip lint (T9), perf68 typed-array guard (T8) | QUEUE_NEXT/R3_1; Q14R6/V8; Q14R4/T8, T9 | LOW |

## C. OFF burn-down (CRV04/D/OFF/<switch>/: each has a HANDBACK with a reason, a red, and a date)
- Turned ON with a gauge and red: rockall, ffx02_bombard_fx, pelsite_wreck95/open95/rear95, desfarcache, desnav, deswalk, desert_v66, bfmantle, plus more from other threads.
- Removal diffs, not landed: ffx02_drawbridge_fx, ffx02_trebuchet_merge (+t1), raider_retask (its CI RETASK rows were already red), flak_v43, fire_lanes_v55, flux_charge, orbital_slots, in_system_jumps.
- Kept OFF with PC rows dated **Tue 15 Dec by 14:00Z**; each goes ON in the 15 Dec cut or is removed Wed 16 Dec: destick30, elephantdrop, vehcard/vehlot/vehparts/citylod, crossbow fx+merge, drawbridge r4b+merge, ballista_fx, trebuchet_fx, tacmapreal, objectives/rungpreset, hitlod (AIBUDGET-DESERT tonight).
- Lesson: name-grep "dead flag" scans miss flags read from data rows ("flag" fields in ffx02.json and req.json card rows).

## D. Known unexplained or held flags (nothing flipped here)
- aifiremove, aigren: hold for tonight's PC AIBUDGET row.
- rockrange, rockvar: claimed in the OFF burn-down; frame row owed.
- bastiondrive/nav/aa: held after the PC g_bastion FAILs.
- sightnative_v68: needs the CRV17B 1.1 DLL in bin/.
- seatshadow: still OFF.

## E. PC owed (full list: QUEUE_NEXT/Q27/PC_ROWS_2026-12-14.md + each HANDBACK)
- Golden re-record: boot_world (survpool6 + rockpal + #95 crash site).
- Real-art error sweep: R2D and T8 ran in the cloud with stand-in art.
- REALFALL, the 3-peer seat race, the R2H Beetle leak bisect.
- Frame rows for the OFF-burn ON items.
