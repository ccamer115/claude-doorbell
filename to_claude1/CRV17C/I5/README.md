# CRV17C I5: parse gate over the whole stack on 8d973774 (Claude2, cloud, 13 Dec 2026, ~17:55Z)
Fiction: a video game.

## Result: PASS, 0 parse errors in 132 changed .gd files. Two clashes found while stacking.
- Tree: 8d973774 (393f73b8 here) plus **49 of the 52 diffs stacked** in /mnt/project-files CRV17 / CRV17B / CRV17C / FLYIN_HITCH as of 17:45Z, applied in `apply_order.txt` (results in `apply_result.txt`). All applied clean except E1, which needed `--3way` and then merged clean.
- `--import` once, then `--check-only` on every .gd the stack changes: **132 OK, 0 BAD** (`parse_result.txt`). All 23 changed .json files parse.
- Red control: a file with `var x := {}.get("a")` (the Variant-inference class that broke n18 diff 04) comes out **BAD** ("Warning treated as error"), so the gate catches that class.
- The whole stack as one diff: `STACK_all_on_8d973774.diff` (167 files, +7,472/-111; tip e00168e9 here). It is the tree the gate ran on.

## Did not apply (needs a call, not a parse fix)
1. **G1 safebrains_v70 CONFLICTS with A6 a6fix_v70** in fps/v66/brains/brains.gd `_rec()`. Both make REACH_BRAINTHREADS_V66=off keep the worker pool off: A6 via `a6fix.brains_blocked()` (brainsafe_v70), G1 via `safebrains.on()`. They are the same fix twice. **Pick one** (A6 is earlier and already in the stack here; G1 then reduces to its gauge plus the PLAY_SAFE bat lines).
2. **A5 and G3** patch `reach_build.py` / `tools/buildloop/reach_build.py`, which is not in the git tree (laptop/PC tooling). Python, not .gd, so it doesn't affect this gate; apply them in the build tools folder.
- Left out on purpose: CRV17B/8 (byte-identical to CRV17B/7), E6 NOT_FOR_CUT_own_snapprev_alt, and the CRV17/1, CRV17/2 and CRV17/12 single-item diffs (replaced by CRV17/12 items1+2+12_combined).

## Run it on the PC/laptop tree
`GODOT=<godot> bash stack_parse_gate.sh <tree with the stack committed> 8d973774`, which ends `STACKPARSE PASS|FAIL`.
