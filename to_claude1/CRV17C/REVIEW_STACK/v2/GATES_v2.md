# REVIEW STACK v2 gates on PC main cdd5b0f4 (Claude2, cloud). Written 20:13Z 14 Dec 2026 (date -u). Fiction: a video game.

Tree: clean cdd5b0f4 (cloud commit 10302446) + 58 commits (cloud HEAD 7389e773). Order, owners and every source diff's sha are in STACK_ORDER_v2.md.
Combined diff: REVIEW_STACK_v2_on_cdd5b0f4.diff, sha256 d1a2605c9e2a74bc1178538f92a5d600edf256d8fb9fe5465324ef4f7c86cd2d, 275 files, +6564/-3020. `git apply --check` is clean on a fresh cdd5b0f4. It needs no fec5a422 step, because v1 is already in cdd5b0f4.
PLAY_SAFE bat: PLAY_SAFE_cdd5b0f4_full.bat (sha256 21292b74). It has 201 switches and 0 missing. It includes cdd5b0f4's own CMDBUDGET, LANBIND, OPSEQ and RESPAWNAUTH lines.
PC copy step for native sight: copy CRV17C/Q14/PCRED4/dll/reach_sight.windows.template_{debug,release}.x86_64.dll into bin\ (bin/DLL_SHA256.txt lists them). On the old 10 Dec DLL, the 1.2 gate keeps sight on GDScript and the golden stays green.

## Gates on the final tree (all GREEN)
| gate | result |
|---|---|
| swreg check | GREEN |
| playsafe_gate (bat above, --dataonly hitfill_v70) | GREEN, 201 switches, 0 missing |
| dupkeys check | GREEN |
| exledger check (with SNDGATE) | GREEN, 510 entries, 0 flagged |
| v70_sound_approved (PC red 7) | PASS: 66 approved, 4 known ruling-B placeholders, 0 unapproved |
| batenv | GREEN |
| rmflag (removed switches stay removed) | PASS |
| growscan | GREEN |
| u5scan | GREEN |
| deadcode | PASS, 0 unreferenced (ftkkit_switch kept as the PLAY_SAFE anchor) |
| covmap | GREEN: 206 switches, 0 red |
| warnscan | GREEN, 0 new, with the V8 baseline ratchet |
| --import | 0 script errors |
| netauth2 gauge (U3 v2 + strikerange) | GREEN: 12/12 ON, and all 12 reds fail |

## Golden 6/6 vs plain cdd5b0f4 (same cloud rig)
| row | result | why |
|---|---|---|
| damage_table, hit_table, wave_schedule, flight_tape, soldier_trace | SAME | |
| boot_world | MOVES, by design | survpool6_v70 (R2M Q1, Costa 18:08Z: Spirit pool 4 -> 6). It adds 2 Cicada pool hulls: CharacterBody3D +4, CollisionShape3D +46, Marker3D +2. With the data flag false the dump equals base exactly (integration thread, GOLDEN_cdd5b0f4.md). |

PC re-bless: boot_world only, with this reason.

## Holds kept (written reason each, coordinator 19:33Z)
- rockpal_v70, badger_r9_v68 (the R10 glbs are not on the PC yet), ffx02_movers_v66 and tacmapreal_v69 keep the PC hold.
- poolwarm_v70 is OFF, dated to the Tue 15 Dec laptop slot.
- drbc12 waits for Costa's host check. The crossbow swap waits for the Tue PC row. The buyold delete waits for after tonight's play.

## Not in v2
- Fold batch 3 tri items and U10 fold batch 4 (3c2b8ee4) wait for Costa's fold OK.
- caps_v70 and smlogcap were superseded by growcap.
- rsg1 was already in. rsg2 was superseded by T1 03 + U2 02.
