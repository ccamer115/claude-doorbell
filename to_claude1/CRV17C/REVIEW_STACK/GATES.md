# REVIEW STACK gates (Claude2, cloud). Written 17:14Z 14 Dec 2026 (date -u). Fiction: a video game.

Tree: clean PC main fec5a422 (cloud commit 9bf6f076) + 136 stack commits (cloud HEAD 04d63fac). Order and owners: STACK_ORDER.md.
Combined diff: REVIEW_STACK_on_fec5a422.diff, sha256 502805362991e5397082cb9e30e3d20cfafcdf8d0bccd048dc2071da8f749a38, 605 files, +17710/-13372.
`git apply --check` is clean on a fresh fec5a422 tree. Paths by top folder: fps 208, tests 201, data 121, tools 41, sim 17, client 5, assets 5 (the Badger R10 .import files), ci 2, docs 2, wfx01 2 (J-80 effects), TEST_BUILD_README.md 1 (shadowgun retire).

## Gates on the final tree (all GREEN)
| gate | result | log |
|---|---|---|
| swreg (tools/v70/swreg/swreg.py check) | GREEN | logs/swreg.txt |
| playsafe (playsafe_gate.py, bat CRV04/D/GATES_fec5a422/PLAY_SAFE_fec5a422_full.bat, --dataonly hitfill_v70) | GREEN, 170 switches, 0 missing | logs/playsafe.txt |
| dupkeys check | GREEN | logs/dupkeys.txt |
| exledger check | GREEN, 505 entries, 0 flagged | |
| batenv check join SURVIVAL_JOIN.bat | GREEN | logs/batenv.txt |
| warnscan gate | GREEN, 0 new vs baseline, 0 parse errors | logs/warnscan.txt |
| --import | 0 script errors | logs/import.txt |
| g_binds (J-97 FULL table) | BINDS RESULT PASS | logs/binds.txt |
| probe_gunlook | GUNLOOKPROBE: PASS (0), SHIP-BOUND 9/9 | logs/probe_gunlook.txt |
| g_trebmissile | PASS | |

Stack fixes made here so the gates stay green (each its own commit, "RS gate fix"): swreg entries for switches that landed without one, dupkeys group declarations, and warnscan fixes. The warnscan fixes were a tacflyer tr->trk rename, @warning_ignore for int division and shadowing, unused locals given a _ prefix, the trebmissile tan->tang and floor->flr renames, and g_sharecap's Squad->SquadScript. None of them changes behaviour.

## Golden 6/6 vs fec5a422+GATES (same cloud rig, utc/time/tag/label/pid ignored)
| row | result | why (measured by bisect, each arm with the mover off = base exactly) |
|---|---|---|
| damage_table | SAME | |
| hit_table | SAME | |
| wave_schedule | SAME | |
| flight_tape | SAME | |
| soldier_trace | MOVES, by design | 4 movers, all AI/feel switches shipped ON: RS 5 aidiff_v70 (difficulty aim/react), RS 10 R9 AI ten (fogdark ... widefront), RS 57 J-80 boltspeed/firerate (Claude1 15:24Z all four ON), RS 93 squadbrain+squaddecide ON. With all of these off in data, the trace equals the base byte for byte (checked on the final tree). |
| boot_world | MOVES, by design | nodes 20916->20922. RS 43 hawkfloat: CollisionShape3D -4 (wheels gone), MeshInstance3D +2, OmniLight3D +1, Node3D +1. RS 82 strike_v69 ON: Node +3, CanvasLayer +1, Control +1. bfinvert: CheckButton +1 (known; settings toggle). |

The PC must re-bless soldier_trace and boot_world with these reasons (golden rule: every move has a written reason). In the cloud the checked-in goldens already differ from the base because of stand-in art (the same 50 SCRIPT ERRORs, missing glb/png, on base and stack), so the comparison is stack vs base on the same rig.

## Not in the stack (pending, with reason)
- R2K fold batch 2 (QUEUE_NEXT/R2K/folds/on_fold1/fold_b2_ALL_on_fec5a422_gates_fold1.diff, b331d28c) and ee417803: handed to the PC lander by the coordinator ruling at 17:07Z. They are not in this cloud stack.
- ffx02_movers_v66 ON: reverted in the stack (RS 64). Stays OFF until the PC row Tue 15 Dec.
- rockrange_v70 / rockvar_v70: stay OFF, PC TIMING_TERRAIN_S1S2 row tonight or Tue 15 Dec.
- survadmit: held.
- HELD by Claude1's rulings: drbc12_v69 ON (Costa's host check), the crossbow swap (Tue PC row), and the buyold delete (after tonight's play).
- Dropped: red-thread CHAIN 8 hourtwo dead-proof gauge (RS 19 reverted; the hourtwo_v58 retire deletes what it loads). prereview_fix 01 goes with it. The first J-97 binds and the look-only binds are superseded by FULL (Costa 16:38Z).
- Already in, so not re-applied: Q6/R2F (RS 39 cumulative), the seatshadow/strike/aaridge ON flips, and vff_fix 04 (the same warnings were fixed by a stack gate fix).
