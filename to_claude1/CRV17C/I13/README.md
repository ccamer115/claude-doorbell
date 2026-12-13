# CRV17C I13: error-path sweep of the stack's new code (result: clean, gate delivered). Fiction: a video game.
Claude2, cloud, 13 Dec 17:49Z. Nothing pushed. No game change (nothing real to fix), so no switch.

## Result: 0 real findings
Scanned every line the stack ADDS to game .gd files (tests/ and tools/ left out):
- 8d973774 + CRV17C/I5 STACK_all (49 diffs) + E9 + E4 + I3 + CRV17B/14c = 79 changed game files: **0 flagged**.
- B5 stall50 (on bare 8d973774): 0 flagged. A4 frozenfix and B7 (do not apply on this tree; read from the patch): A4's two JSON reads are guarded (`if FileAccess.file_exists` + `is Dictionary`), B7 is a test only.
What the scan looks for on added lines:
- GETVAR: `get_var(` / `bytes_to_var(` without `allow_objects false` (E3's navbake read passes false explicitly: OK).
- FOPEN: `var f := FileAccess.open(...)` with no null test in the next 4 lines, or a chained `FileAccess.open(...).method`. Every new open in the stack tests for null (friendpack sha, heldtoken token file, sightcast/farhitnow flag reads, precut, recorder).
- JSON: `JSON.parse_string(...)` whose result is used within 6 lines with no `is Dictionary` / null test. Every new reader uses `d if d is Dictionary else {...}` or a file_exists guard plus a type test.
- GETNODE: `get_node(` (not `_or_null`) in net code (fps/v67/net, vehnet, survnet, v69 lan, the v70 net helpers): none added.
Side note (not an error path): `fps/v70/frozenfix/frozenfix.gd long_drop_m()` re-reads its json on every call; fine if called on a frozen arrival only, worth a cache if it ever runs per tick.

## Gauge `tests/v70errpath/scan_errpath.py` (in the diff; python, no Godot)
`python3 -I tests/v70errpath/scan_errpath.py <tree> <base sha>` -> `I13SCAN 0 flagged in N changed game files`, exit 0; any finding prints `I13 <KIND> file:line code` and exits 1.
Red control (measured): a scratch commit with one planted defect of each kind (unchecked open, get_var(true), unguarded JSON use, chained open, net get_node) -> **5 flagged, exit 1**; removed afterwards.
Suggest adding it to precut next to the I4 opcode gate (run on the cut stack vs 8d973774).
