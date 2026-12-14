# Gemini code review pack: Project Reach V70 on PC main fec5a422 (v2)
Version 2, written 16:46Z on 14 Dec (date -u); it replaces v1 (14:09Z). Fiction: a video game (Godot 4.7.2, GDScript). Every count below is copied from the file it names, with that file's own time. The stack owner refreshes them at stack close.

## 1. What to review
- **Base:** PC main fec5a422.
- **Stack:** REVIEW_STACK/STACK_ORDER.md lists every diff delivered today, in apply order. Each row gives commit, source sha, owner, result, switches turned ON, switches removed, and size.
  - Combined diff: REVIEW_STACK/REVIEW_STACK_on_fec5a422.diff. Gate results: REVIEW_STACK/GATES.md.
  - At 16:45Z the stack had 104 commits: 78 applied clean, 3 applied 3-way, 15 hand-merged, 4 gate fixes, 2 reverted.
  - Those commits turned 69 switches ON and removed 56 dead flags. 1 switch went back OFF: ffx02_movers_v66, reverted until the PC row on Tue 15 Dec.
- **Pre-review notes, by area:**
  - REVIEW_STACK/PREREVIEW.md (gates, tests, PLAY_SAFE)
  - PREREVIEW_net_lan.md
  - PREREVIEW_vehicle_flight_fx.md
  - Their follow-up fix diffs: prereview_fix/, net_fix/, vff_fix/.

## 2. The rule: nothing ships OFF (Costa, 14 Dec 14:07Z, standing)
- Every V70 change is a switch:
  - a data flag (data/v70/<name>.json)
  - code under fps/v70/<name>/ (or sim/, net/)
  - an env override REACH_<NAME>=on|off, which beats the data
- A change ships **ON**. Each switch also has:
  - an off line in PLAY_SAFE_fec5a422_full.bat (CRV04/D/GATES_fec5a422/), so PLAY_SAFE runs the old code;
  - a gauge with a **red control** (switch off or a planted fault) that was seen failing.
- A switch may stay OFF only with a written reason plus an ON date or the PC row that decides it.
- A dead flag (code never reads it, or a fold pinned it) is **removed**, not left OFF.

## 3. Switch burn-down today
Source: CRV04/D/OFF_BACKLOG.md. It started at 14:12Z with 138 OFF flags, every false bool in a data flags table on fec5a422.

| status | rows |
|---|---|
| ON now (gauge PASS, red FAIL, PLAY_SAFE line) | 62 |
| Removed / retired (dead arm deleted; goldens or gauges identical before/after) | 28 |
| OFF, dated: tonight's PC AIBUDGET rows (aifiremove, aigren, bound, hitlod...) | 7 |
| OFF, dated: Tue 15 / Mon 15 Dec PC rows (draw-merge, rocks, packsign, poolwarm, n18...) | 12 |
| OFF, Costa's call (design rulings, strategy-game rows) | 15 |
| OFF with a written reason, no date yet (OFF_REASON.md in each folder) | 13 |
| post-demo | 1 |

How the rows were counted: this is the table's own status column at its 16:13Z refresh, plus two rows decided after it. crashbake_v66 went ON and hitlod_v66 was dated tonight. Removing simlod_v65 (SIMLOD-BIAS FAIL) is counted under removed.

Each row's folder is CRV04/D/OFF/<switch>/. It holds STATUS.md (first line dated), the diff, the gauge logs ON and red, and the PLAY_SAFE line.

## 4. Gates (each with a red seen failing)
| gate | what it checks | state on the stack |
|---|---|---|
| swreg (tools/v70 swreg) | every switch registered with reader, env, data and doc; 1,024 switches | GREEN after stack fix RS 96 (15 late entries) |
| playsafe_gate.py | every ON switch has a PLAY_SAFE off line, and every line has a reader | GREEN; 11 no-reader lines reported for removal 16:37Z (PREREVIEW.md section 2) |
| dupkeys | one value, one home: duplicated data keys must be declared | GREEN after stack fixes RS 97 and RS 102 |
| exledger (QUEUE_NEXT/R3_3/v70_exemptions.md) | every exemption in every gate list has a written reason | 468 entries in 8 lists, 0 UNEXPLAINED (RED if any), 15 weak notes |
| warnscan (QUEUE_NEXT/R2I) | GDScript warnings in v70 files vs a tightened baseline | v70 warnings 97 to 31; 19 new from stacked files fixed in RS 98 |
| exit codes (QUEUE_NEXT/R3_2 + PREREVIEW.md section 3) | a gauge's verdict is its exit code (1 on FAIL), not only a printed line | 21 v70 tests fixed at R3_2, 2 more at pre-review; 3 FF3/net gauges print FAIL with exit 0, and their runners are being checked |
| goldens (tests/golden) | damage, hit_table and waves byte-identical where a change claims no effect | A/B identical for removals and inert flips (per row) |

## 5. Gameplay changes in this stack (not just switches on)
- **J-97 gun binds (Costa 16:38Z), 11 binds.** These three change gameplay:
  - Warthog LRV chaingun takes LMB at 14 rounds/s (rotaryfire_v70).
  - Wolverine 12-rocket salvo replaces its AA cannon (salvofire_v70).
  - Warthog rocket pod becomes a salvo (salvofire_v70).
  - The other 8 binds are look-only. Handback: CRV04/D/OFF/tracers_v66/binds/HANDBACK_binds.md.
- **Killcredit:** the joiner gets kill feed lines and points (killcredit, Costa 11:49Z).
- **LAN authority:** host-side checks on joiner packets: airclaim, hitbudget, seatconfirm, driveseq, salvoclaim. This is HIGH risk; see PREREVIEW_net_lan.md.

## 6. What the cloud could not check (PC owed)
- The full list is QUEUE_NEXT/Q27/PC_ROWS_2026-12-14.md, plus the PC row named in each OFF/<switch>/STATUS.md.
- Main ones:
  - AIBUDGET-DESERT (100/200 soldiers) tonight
  - frame rows for rocks and draw-merge, Tue 15 Dec
  - LAN 3-peer seat race and Marines' follow walk
  - GUNLOOK-BINDS look/feel, Tue 15 Dec
  - real-art error sweep
- Cloud logs carry missing-art noise from stand-in models. A cloud PASS on a look or feel row is not a verdict.
