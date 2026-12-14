---
id: QUEUE_NEXT refill 2 item A (R2A) FLAG-vs-COMMENT GATE
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE
finished_utc: 2026-12-14T13:37:14Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Gate built. It is RED on main 3b73c817: 7 flags disagree with their own comments. No flag was flipped.

## What was done (all measured)
- New tool `tools/v70/flagdoc/flagdoc.py` with an allowlist `tools/v70/flagdoc/allow.json` (shipped empty). Tooling only, so there is no game switch and no PLAY_SAFE line.
- For every bool flag in data/v70/*.json, it reads the claim in the file's own "_" comments ("default on", "data on", "ON = data default" / "default off", "landed off", "ships off", "off until", "stays off", "except <flag>: OFF"). Text after "Earlier:" is history and is not read. When a comment holds several claims, the last one wins, because later notes are appended at the end. A flag with no comment claim falls back to its reader's header ("flags.<name> (true|false)"), and a reader header that disagrees with the data also fails.
- Result on main 3b73c817: 114 flags; OK 67, FAIL 7, UNSTATED 40 (no claim anywhere, so not a failure). Full table: FLAGDOC_TABLE_main_3b73c817.md.

| flag | data | the words say | where |
|---|---|---|---|
| aifiremove_v70 | OFF | ON | "Default ON (Costa 14 Dec 02:08Z ...)" |
| aigren_v70 | OFF | ON | same |
| rockrange_v70 | OFF | ON | "Costa 14 Dec 02:08Z: default ON" |
| rockvar_v70 | OFF | ON | same |
| desfarall_v70 | OFF | ON | "Default ON (Claude1 ruling 13 Dec 16:56Z)"; reader header says (true) too |
| seatshadow_v70 | OFF | ON | same as desfarall |
| hovernoboost_v70 | ON | OFF | "MONDAY diff: default OFF" (stale words or a wrong flag) |

- desfarall and seatshadow were not on Claude1's list. They read OFF in data on main, but both their comments and their reader headers say ON.
- The bastion flags (bastiondrive/nav/aa) are all OFF in data, and nothing in bastion.json or bastion.gd claims a default, so the gate lists them as UNSTATED and cannot fail them. Their J-20261214-03 hand-back says "Three switches ... all ON", so they belong with the 7 rows above for a decision. If the PC wants the gate to catch them, add a "Default ON/OFF" sentence to bastion.json.
- Friendline, netcap, hawkfix, mothfx, packsign, rockall, survadmit and n18 read OFF and say "Landed OFF" or "Default OFF", so they pass.

## Where it is
- /mnt/project-files/CRV17C/QUEUE_NEXT/R2A/R2A_flagdoc_gate_on_main_3b73c817.diff (2 new files; applies clean to 3b73c817, checked in a fresh worktree)
- FLAGDOC_TABLE_main_3b73c817.md, gate_run_main.log, gate_run_allow7_green.log, selftest.log

## Checks run (incl. red)
- Red: the gate on main gives RED with 7 FAIL (exit 1). `--selftest` builds a scratch tree with 7 cases (mismatch, "Landed OFF" after "Default ON", "Earlier:" history, an except clause, a reader-header mismatch, unstated, allowlist) and gives GREEN. Remove the except-clause handling and it goes RED: during the build it misread crv17b_c2's six ON flags as OFF.
- Green arm: with the 7 flags on a scratch allowlist, the gate gives GREEN (exit 0). The shipped allowlist is empty.

## Ready to fold in on the PC?
1. git apply R2A_flagdoc_gate_on_main_3b73c817.diff
2. python tools/v70/flagdoc/flagdoc.py . --md flagdoc.md  (RED until each of the 7 is settled)
3. For each row, either flip the data (Costa's call, since 02:08Z said default ON for aifiremove, aigren, rockrange and rockvar), fix the words, or add an allowlist row with a reason.

## Costa said
- 14 Dec 02:08Z (relayed): default on; anything that could cost frame rate needs a before/after.

## Questions / blockers
- Should desfarall, seatshadow and the bastion flags be decided together with Claude1's list?

## Proposed next job
- Hook flagdoc.py into precut.py next to dupkeys and playsafe_gate once the 7 rows are settled.
