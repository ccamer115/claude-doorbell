---
id: QUEUE_NEXT refill 3 item R3 (R3_3) exemption ledger
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:25Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# The tree has 468 exemptions across 8 lists. Every one has a written reason (0 UNEXPLAINED); 15 carry a note, and docs/v70_exemptions.md is generated with a gate.

## What
- tools/v70/exledger/exledger.py (new, tooling only): write / check / selftest. It collects every exemption list a gate reads on fec5a422:
  - KNOWN_REDS (22)
  - dupkeys declarations (119)
  - golden re-record rows RR-* (24)
  - golden known-line findings (3)
  - playsafe_gate --exempt/--dataonly (2)
  - swreg kept code (3)
  - one_damage baseline files (19)
  - timing arm tags speed/tuning (276)
- Each entry is one row: item, who, date, written reason. Who and date are read from the entry's own text. The cloud tree has one commit, so git log can't add them here. The PC can, with git log -S.
- check is RED (exit 1) when any entry has an empty or weak reason ("known", "pre-existing", "-"), or when a KNOWN_REDS line has no record (the gate ignores those). REACH_EXLEDGER_V70=off is the gate's red control.
- Diff R3_3_exledger_on_fec5a422.diff touches 2 files (the tool and docs/v70_exemptions.md). It applies on a fresh fec5a422. No gate or data file was touched.

## Findings (measured on fec5a422)
- 0 UNEXPLAINED and 0 KNOWN_REDS lines without a record, so check is GREEN (check_tree.log).
- 13 KNOWN_REDS records point at docs/notes/v55_1, v64 or v65 files that are not in this tree: REDS_PLACED.md, PROOF/HANDBACK.md, AUDIT_TABLE.md, bound/HANDBACK.md and DROPMODE/HANDBACK.md. The reason is written in the line itself, but the record can't be opened from the cut. The PC should copy those notes in or repoint the records.
- 2 golden findings are "It is pre-existing" only: the npc60_grid meta ERROR from director._near_miss, and the R22 spirit hull skin ERROR. They are printed and not judged, and have no owner or fix date. This is a weak reason, listed as a note.
- Who is missing for all 119 dupkeys groups (they have a "why" but no "who") and for 272 of the 276 arm tags. Date is missing for most entries outside the golden rows. These are listed per source in the Counts table, and git log on the PC can fill them.
- Not in the tree, so not in the ledger: R2A's flag-vs-comment allowlist (allow7; R2A folder, not landed) and the README_REBASE item 3 dupkeys re-declarations (20 groups on HEAD; another thread). Rerun write after they land.

## Checks
- selftest PASS (selftest.log):
  - A clean tree is GREEN.
  - Who and date are read from the text.
  - A KNOWN_REDS line with no reason or record gives RED (exit 1, seen failing).
  - A dupkeys group with an empty "why" gives RED (seen failing).
- On the tree: GREEN, 468 entries.

## Ready to fold on the PC
1. git apply R3_3_exledger_on_fec5a422.diff
2. Run python -I tools/v70/exledger/exledger.py write . and then check . on the cut.
3. Add check to precut if wanted.
