# R3 (refill 28): stale rows in the art and PC lists - CLEANUP LIST ONLY (rule 14: nothing deleted or edited)
Claude2 cloud, 15 Dec ~07:55Z. Checked against PC main 40c89b29 data (tree /root/w/m40). Fiction: a video game.
Lists read: Q4/ART_READY_LIST.md (art), RED/in/TRACKER_ROWS_ASTRA_a-items.md (Astra tracker), Q14R7/X7/PC_ROWS_TUE_2026-12-15.md (the PC's Tue list; it supersedes Q27/PC_ROWS_2026-12-14.md), docs/v70_pc_rows.tsv (in tree), data/v68/engsock_models.json, CRV04/D/OFF/engglow_sockets_v68/HANDBACK.md.
Action words: RETIRE = drop the row; REWORD = keep the row, fix its text; ADD = a row is missing.

## Art lists
| # | Row (where) | Why stale (checked) | Action |
|--:|:--|:--|:--|
| 1 | Banshee engine-glow pin: data/v68/engsock_models.json craft "banshee" status "PENDING-MODEL, waiting for Costa's pick of the new Banshee ... draws the old N12 banshee_R2_art" (7 Dec) | The Moth (renamed Banshee) is bound: mothp3_v69 ON, overlay Moth_P3_game_LOD0.glb (data/v69/mothp3.json). Costa's "make sure the new one is used" is met by mothp3. Test-only file (tests/engsock/modelrow.gd reads it; nothing in the game). | RETIRE the PENDING text, or pin Moth_P3 by running tools/engsock/make_pins.py on the PC (real glb needed). Q4 section D asks the same |
| 2 | engglow_sockets_v68 HANDBACK "Owed": "Costa's engsock note: make sure the new one [Banshee] is used; check ENGSOCK_R2b landed" | Same as 1: the new Moth is drawn. The in-game engglow row (tests/engglow/gauge.gd) is still owed on real models | REWORD: keep only the in-game engglow row (PC, real models incl. Moth_P3) |
| 3 | Astra tracker a-redo6 "plan 8-10 Dec, end 11 Dec", a-f2 "plan 4-7 Dec", a-ff "plan 8-10 Dec", a-dmg "plan 11-15 Dec" | All plan dates are past; Astra banked (~13% usage left 14 Dec). Rows are not done, only their dates are stale | REWORD dates to "after Astra's reset" (Costa/Claude1 own the tracker) |
| 4 | Q4 D: units_skin_v66 (J-122 skin) | Still OFF in 40c (data/v66/skinfold.json) and expired at V69 in swreg; also X7 E5 asks a look. Not stale yet, but a pair of rows for one decision | REWORD: one row (X7 E5) owns it |

## PC list (X7, written on cdd5b0f4 for Tue 15 Dec)
| # | Row | Why stale (checked on 40c89b29) | Action |
|--:|:--|:--|:--|
| 5 | Header "Base: PC main cdd5b0f4 + tonight's stack" | PC main is 40c89b29 now (v6, v7a, v7b, v7c landed) | REWORD base; rows naming HELD diffs "on cdd5b0f4" need the 40c versions |
| 6 | B1 AAR close "on cdd5b0f4 + aarexit diff (68549ec7)" | aarexit_v70 is ON in 40c data: the diff landed | REWORD: run on 40c as is, no diff |
| 7 | B2 Bastion on Rim (PC5 diff, g_bastion parts) | Superseded by the G21b seat job: CRV17C/QUEUE_NEXT/BASTION/PC_BASTION_ROWS.bat (refill 19 I3; bastview/bastgunner/bastramps/bastionr6 + g_bastion) | RETIRE B2, point to PC_BASTION_ROWS.bat |
| 8 | B6 Pelican i93/i94 close: red `REACH_PELSITEPAINT_V66=off` | pelsitepaint_v66 was REMOVED by FOLD1 (5cd924e9; data/v70/removed_flags.json): the env does nothing, so the red cannot fail | REWORD: drop that red (PEL93 probe only) |
| 9 | C2 Survadmit host 15:30 "decides survadmit ON 15 Dec" | survadmit_v70 already ON in 40c (Z3 ON, ceiling 140) | REWORD: a frame check of the ON state, no decision |
| 10 | C4 "rockrange/rockvar ON if T1 in budget" | rockrange_v70 and rockvar_v70 already ON in 40c (rockfar_v70 still OFF; rockpal ON) | REWORD: decision is now only rockfar; rockrange/rockvar = frame check |
| 11 | C12 smlogcap Kerel soak `ri_kerelsoak.gd` "smlogcap on/off" | smlogcap_v70 REMOVED (merged into growcap_v70, 0defc63a): its env is dead | REWORD: growcap on/off only |
| 12 | D6 Bastion LAN rider "carried (D8 gap)" | Still a real gap (G21b handback: platform velocity 0, rider not carried). Not stale; move under PC_BASTION_ROWS | REWORD (pointer only) |
| 13 | A3 "copy CRV17B/DLL into bin" | Later DLL builds exist (I10 dll_with_I6_joinerai, Q-items); which DLL the PC must copy should name the newest SHA | REWORD: name the newest DLL folder + sha (PC/Claude1 to confirm) |
| 14 | "Not on Tue" objectives_v59/rungpreset_v59 "Wed 16 Dec" | still OFF in 40c (mapb.json): row valid, date tomorrow | keep |

## Missing PC rows (ADD)
| # | Switch | Note |
|--:|:--|:--|
| 15 | farmarine_v70 | ON in 40c (17166c51), no line in docs/v70_pc_rows.tsv |
| 16 | spacetick_v70 | ON in 40c (7d5a9f9a), no line in docs/v70_pc_rows.tsv |
| 17 | beaconbind_v70 | O5 (not landed yet): "cloud gauge only (tests/v70beaconbind)" when it lands |

Not judged here: X7 rows whose decision date is 16 Dec (pending, not stale); Q27 (superseded by X7 as X7's header says).
