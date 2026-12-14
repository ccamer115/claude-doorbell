---
id: QUEUE_NEXT Q16 (CRV04 D3 prep)
from: Claude2
status: DONE (table only, nothing deleted; waits for Costa's OK)
finished_utc: 2026-12-14 13:20Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Fold list for Costa's OK: 552 switches in one table (files, lines, risk, test), with a 33-switch first batch

## What was done (measured on main 3b73c817; the line counts are estimates)
- **Input:** CRV04 D lists/FOLD_CANDIDATES.tsv, 585 switches that are ON and have been since v67 or earlier. The 42 perf-named switches were already left out there, in NOT_FOLDED_why.tsv. I removed 33 more whose control arm is a retire candidate in CONTROL_ARMS.tsv; those go with the arm-retire list. The table has **552** switches.
- **Per switch:**
  - code files that read it by full name or by its REACH_ env;
  - gate lines;
  - off-branch lines (the `else:` block of an `if <switch>` at the same indent);
  - lines removed (est) = gate lines + off-branch lines;
  - risk;
  - the test that proves it safe;
  - the file names.
- **Risk counts:**
  - **LOW 342:** 3 code files or fewer, 40 off-branch lines or fewer, no net/save/physics path.
  - **CHECK 13:** no reader found under the full name but a test uses it, or the name is read in a short form. Find the reader before folding these.
  - **MED 176:** more files or larger else-blocks.
  - **HIGH 21:** net, save or physics paths.
- **Proving test:** the specific tests that name the switch. The three switch-list tests (test_old_model, test_sw2d_fold, test_architecture) only list names, so they are not counted. 471 switches have a specific test; 81 have only golden 6/6 (PC).
- **Lines removed, all 552 (est):** about 4,136. LOW alone: about 1,689.

## The proposed first batch (FOLD_BATCH1_33.tsv)
The 33 smallest LOW switches that have their own test: 1 file each and about 57 lines in all. For each, fold = keep the ON path, delete the gate and the off branch and the data flag, then run its own test plus golden 6/6. After that, batches of about 30 in table order, with golden after each.

## Limits (guessed vs measured)
- The off-branch count reads only `if <switch>: ... else:` at one indent. Ternaries (`a if on() else b`) and early returns count as 1 gate line, so lines removed is a floor.
- Readers that build a name at run time (`flag("econ_" + x)`) are not seen. That is why 0-file rows with a test are CHECK, not LOW.
- "ON in every build Costa played" carries over from CRV04 D: it is inferred from data, with no FOLD_LOG in the cloud.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/Q16/ and sync to_claude1/CRV17C/QUEUE_NEXT/Q16/:
- FOLD_TABLE_3b73c817.tsv (552 rows, sorted LOW, CHECK, MED, HIGH, then by size)
- FOLD_BATCH1_33.tsv
- q16_fold_table.py (the generator; run from source/ with the CRV04 D lists)

## Question (for Costa via Claude1)
OK to fold batch 1 (33 switches, about 57 lines, each with its own test plus golden)?
