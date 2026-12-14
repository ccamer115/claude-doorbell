---
id: QUEUE_NEXT refill 3 item R6 (R3_6) duplicate logic in v70
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:29Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Two real copy-paste families in the hit and seat paths are now folded into one owner each: the token bucket (6 copies) and the joiner seat read (2 copies). Gauges give identical numbers, and a planted fault in each shared copy turns them red. The rest is switch-reader boilerplate, reported but not folded.

## Scan (fec5a422, all 664 funcs in fps/v70; scripts dups.py and fdups.py in this folder)
- Function-level duplicates (same normalized body, at least 6 lines, in more than one file) are in func_duplicates_fec5a422.txt.
- Duplicate blocks of 15 or more normalized lines are in block_duplicates_15lines_fec5a422.tsv.
- The scan found three kinds of duplication.

| family | copies | lines each | where | proposed single owner | action |
|---|---|---|---|---|---|
| token bucket take() (hit/claim budgets) | 6 | 7 | smallbudget, blastbudget, hitbudget, chatrate, inputflood, salvobank | fps/v70/tokenbucket/tokenbucket.gd | **FOLDED** (covered by EE1, salvoclaim, ff1 and joinhit) |
| joiner seat read from vehnet (seat claim path) | 2 | 20 | airclaim._seat_live, joinhit._seat | fps/v70/netseat/netseat.gd (of(vn, from)) | **FOLDED** (covered by airclaim, joinhit, ff1 and ff3m) |
| switch reader preamble: _data(), on(), val(), count(), reset() | about 80 files in several variants (on() 12 lines x 20, 11 x 15, 6 x 13, 12 x 6 ...) | 6-30 | almost every fps/v70 module | a shared fps/v70/swread.gd reader (name -> cached flag/env/override) | NOT folded: no gauge covers 80 switches at once, and each copy has small differences (env read once vs every call, override, _v cache). Propose a post-demo fold, one diff per 10 switches, each with its switch's own gauge plus the playsafe_gate runtime run. |
- Kill credit paths: no duplicate. killcredit is the only owner; world.gd wraps it once.
- Hit math: no duplicate block of 15 or more lines in v70. The shared parts are the bucket (folded) and the seat read (folded).

## The fold (R3_6_fold_tokenbucket_netseat_on_fec5a422.diff, 10 files: 2 new, 8 edited, -82/+8 lines in the old files)
- Each old function keeps its name and signature and now calls the shared copy, so every caller is unchanged.
- No switch was added. This is a pure fold with the same behaviour, so there is no PLAY_SAFE line. Each family's own switches (smallbudget_v70 and the rest, airclaim_v70, joinhit_v70) still turn their code off as before.
- It applies on a fresh fec5a422. Q8 05 seatrole (rebase_fec5a422) still applies on top.

## Checks (logs/)
| gauge | after fold | before (fec5a422, same cloud) |
|---|---|---|
| EE1 | PASS legit_refused 0, attacks 0, 52 rows | same |
| ff1 | fix 0 / on 7 | same |
| airclaim | PASS | same |
| salvoclaim | PASS 0 bad | same |
| joinhit | PASS 0/0 (176 client_world script errors, same count as before) | same |
| FF3M | fix 0/0/0 | same |
| killcredit | PASS 0 bad | same |
- Reds: logs/MUTATION_*, each run with a fault planted in the shared copy and then reverted.
  - With the bucket never limiting: EE1 FAIL attacks_through 8, salvoclaim FAIL 1, airclaim FAIL (tank_shell, burst).
  - With netseat returning nobody: joinhit FAIL legit_bad 3.
  - This proves the gauges reach the shared code.
