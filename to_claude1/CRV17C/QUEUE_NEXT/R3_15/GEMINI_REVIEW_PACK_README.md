# Gemini code review pack: Project Reach V70 switches on PC main fec5a422
Version 1, 14:09Z 14 Dec (date -u). Next update 20:30Z. Fiction: a video game (Godot 4.7.2, GDScript). Built from the CRV17C STATUS/HANDBACK files and the 3b73c817 -> fec5a422 diff. Nothing here was re-measured.

## How to read the code
- Every V70 change is a switch: a flag in data/v70/<name>.json, code in fps/v70/<name>/, and an env override REACH_<NAME>_V70=off. With the switch off, the old code runs exactly. PLAY_SAFE.bat turns every switch off.
- Each change has its own gauge under tests/v70<name>/ (or a shared gauge, listed below). Every gauge has a red control: the gauge run with the switch off, or with a planted fault, which must FAIL.
- Cut gates (GREEN on fec5a422, CRV04/D/GATES_fec5a422): the switch register (tools/v70 swreg), playsafe_gate.py (141 switches), and dupkeys.

## A. Landed on main fec5a422 (3b73c817 -> fec5a422: 118 files, 17 items)
| area | switches (all ON unless noted) | gauge / red | review risk |
|---|---|---|---|
| LAN authority + input | airclaim, inputflood, chatrate, renamelock, hitbudget, smallbudget, blastbudget, drivepace, seatgun, ff1fix | tests/v70ff1/ff1_gauge.gd + tests/v70ee1/ee1_gauge.gd; tests/v70airclaim | HIGH: host-side checks on joiner packets; look for unchecked dict keys and types in _dispatch handlers |
| LAN seats / drive | seatconfirm, driveseq, salvoclaim + salvobank | tests/v70seatconfirm, v70driveseq, v70salvoclaim | HIGH: seat races. The 3-peer seat row is PC owed (cloud joiners can't board) |
| LAN kill credit / feed | killfeednet, ff3mfix (recent pilot, replay dedupe, rejoin points) | tests/v70killfeednet, tests/v70ff3m/g_ff3m.gd | MED: rejoin uses a new peer id, so the seat moves through world._rejoin |
| LAN squads | marinelan (joiner buys Marines through the host), followlan (they follow the joiner) | tests/v70marinelan (9 rows + ENet pair), tests/v70followlan 5/5 | MED: the follow walk is PC owed |
| Snapshots | snapchunk (T_SNAP max 1,193 B at 200 soldiers) | tests/v70snapchunk, tests/v70snapsize | MED: VSNAP breaks at 42 vehicles; the vsnapchunk fix is pending (B) |
| Saves | cfgmigrate, heldatomic, shastamp, payloadmig (+ savesafe, saveblobsha) | tests/v70saveblobsha + CRV04 C gauge 16/16, 5 reds | MED: file writes (atomic rename, sha stamp) |
| Flight | lightcap + zkeepsink (hover runaway 175 m/s fix), tankfp (Rhino gunner view) | tests/v68moth/gauge_moth.gd; tests/v70tankfp 13/13 | LOW |
| World / AI | ringcover (stays off until the PC nav bake, by design), stormq (storm queue log) | tests/v70ringcover, tests/v70stormq | LOW |
| Register | swreg (1,024 switches + 112 arms) | gate + selftest | LOW (tooling) |
| OFF on main | seatshadow_v70 (OFF in data, PLAY_SAFE line present) | tests/v70seatshadow | Needs a written reason or an ON date under Costa's 14:07Z no-OFF rule |

## B. Diffs handed back today, not yet on main (base and sha are in each folder's HANDBACK)
- J-42 rock stack: rockpal ON + rockfar OFF (FF2/rockcell2/J42). boot_world moves by -34 rock MMIs. Declared intended: RED/T4_bootworld_rockpal.
- beetlewalk (rebased on fec5a422, 336b162d), hawkfloat (HAWKBEETLE, ON, 11/11), R9 rebase (11641128: tacmap + wall-of-fire stack, 10 switches), Q18 enginehud (78671162), Q29 vsnapchunk (592d95f6), Q13 aidiff/aipulse/aitells.
- Gates: CRV04/D/GATES_fec5a422 (register + playsafe reader fixes). DUPKEYS declarations need a redo on fec5a422 (rebase task 3).
- Fix only, no switch: R2D npc60 get_meta guard (2e4d9ac0, 1 line).
- Tests only: Q15 (5 gauges), Q21 fort AA pick, R2C (10 gauges), R2I warnscan, R2A flagdoc gate.
- Prepared, NOT for this cut: R2N Spirit fold, Q16 fold table / batch 1 (Costa OK'd batch 1; it lands through the 6f thread).

## C. Known unexplained flags (comment says one thing, data says another; nothing flipped)
| flag | data | issue | who decides |
|---|---|---|---|
| rockrange_v70, rockvar_v70 | OFF | comment says default ON. Frame cost: +43 draws/view, LOD0 tris about 2x | PC row TIMING_TERRAIN_S1S2.bat |
| bastiondrive/nav/aa_v70 | OFF | comment silent (UNSTATED in the R2A table) | Bastion handback J-20261214-03; PC row |
| aifiremove_v70, aigren_v70 | OFF | comment says ON | PC AIBUDGET 100/200 |
| desfarall_v70 | OFF | comment mismatch (R2A) | open |
| hovernoboost_v70 | ON | comment says OFF (R2A) | open |
| seatshadow_v70 | OFF | see table A | open |

## D. What the cloud could not check (PC owed; full list in QUEUE_NEXT/Q27/PC_ROWS_2026-12-14.md, 52 rows)
- Real-art error sweep: the cloud log is mostly missing-art noise (R2D).
- 3-peer seat race, the Marines' follow walk, the VSNAP 42+ vehicle pair.
- Frame rows for rock/terrain and the AI budget.
- Golden re-record of boot_world with rockpal ON.
