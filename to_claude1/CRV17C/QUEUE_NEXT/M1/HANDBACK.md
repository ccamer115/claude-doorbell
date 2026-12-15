# M1: V70 switch manual, generated (15 Dec, cloud). Diff M1_on_v7b.diff (sha256 252030fa...), on v7b b41d8750. Tooling and docs only. Nothing deleted.

## What
`tools/v70/swman/swman.py` writes ONE table of every v70 switch in data (267 rows: 261 ON, 6 OFF) to `docs/v70_switch_manual.md` (people)
and `docs/v70_switch_manual.tsv` (the PC runner: tab-separated, header row). Columns:
switch | what (one line) | default (data now) | PLAY_SAFE line (exact `set "..."` text from the bat) | gauge | red | PC row | owner | job.
It reuses tools/v70/swdoc's scan of the tree + swreg, so it stays current; `check` is RED when either file is stale.
- what = the register note's first sentence, else the data json _comment/_doc first sentence.
- PC row = --pcrows <tsv> if given, else the OFF backlog STATUS.md (--status, as swdoc), else a PC_ROW* file in the gauge dir, else a "PC row ..." phrase in the register/data text, else "-".

Run: `python3 -I tools/v70/swman/swman.py write . --playsafe PLAY_SAFE_11273cdc_v7c.bat [--status CRV17C/CRV04/D/OFF] [--pcrows <tsv>]`.
The in-tree files were written WITHOUT --status (so `check` is reproducible on the PC without the shared folder): 6 switches name a PC row.
PC runner copy WITH the OFF-backlog status: v70_switch_manual_WITH_OFF_STATUS.md/.tsv here (14 name a PC row).

## Findings the manual surfaces (counts from the v7c bat)
- ON with no PLAY_SAFE line: 2: drbc12pit_v70, hovercamlock_v70.
- With no gauge in the register or a test dir: 1: buyold_v70.
- Only 14 of 267 switches name a PC row anywhere. The PC's row list would fill the column: pass it as --pcrows (switch<TAB>row).
- `swdoc.py check --playsafe PLAY_SAFE_11273cdc_v7c.bat` is RED on v7b: docs/v70_switches.md was written from the v7 bat. That is the stack thread's at the v7c cut, not M1's.

## Checks
- selftest PASS: row content right; fresh -> GREEN; changed PLAY_SAFE line -> RED; new switch in data -> RED.
- check on v7b with the v7c bat: GREEN. With a wrong bat: RED, rc 1. REACH_SWMAN_V70=off: prints stale, rc 0 (the gate's own red control).
- u5scan GREEN. The diff touches only tools/v70/swman/ and the two generated docs.

## Owed
- The PC row list as a TSV for --pcrows (whoever owns K4's combined PC run bat).
- Add `swman.py check` to ci/verify.sh --v70 next to swdoc once the stack lands (one line).
