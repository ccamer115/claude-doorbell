# B9 ship checklist: one file for tomorrow night (docs/v70_ship_checklist.md)
Diff B9_ship_checklist_on_v3.diff on e7219965 + REVIEW_STACK v3 (3 files):
- docs/v70_ship_checklist.md (new): NO-OFF rule + frame rule, the "one diff = complete item" list (data ON, reader, gauge naming the switch, exit codes 0/1/3, red on its own row with exit 1, PLAY_SAFE line, swreg entry whose note names gauge + red, removed-flags ledger, JSON edit rule, headers), all gates with exact commands and GREEN lines, the hand-back folder layout, and the cloud rig.
- docs/v70_architecture.md: points to the checklist; PLAY_SAFE bat name now e7219965 (207), was cdd5b0f4 (201).
- tests/v70testskip/lint_skip.py: with no dir it scanned 0 files and printed PASS (same blind pattern as flagdoc). Now exit 2. `lint_skip.py tests` = TESTSKIP PASS 0 rows, 2283 files.
No schema change: swreg gauge/red go in the existing `note` field (no new keys; no new design).
