# I5 v3 (13 Dec ~17:57Z): STACK_all_v3_on_8d973774.diff (sha 61f92b37) = v2 + CRV17C/F11 jetkeep/veltrace (arrived 17:52Z, just after v2). It applies clean; its 5 changed .gd files parse OK (so 223/223 overall). Use v3.

# I5 v2 (13 Dec ~17:55Z): STACK_all_v2_on_8d973774.diff (sha 468a54b3) REPLACES v1. Parse gate PASS, 0 of 218.

- Now includes every per-item .patch file: CRV17 3, 5, 6, 8, 9; CRV17B 3, 4, 5, 6; CRV17C A4, E4, E9, and the test-only B3, F8, C2 part1+2 and I4 opclash gate. It also includes the deliveries since v1: CRV17B 14c, B5 **stall50** (instead of B5_slowlevel_gauge, as its README says), G2, I4, I9, I13. Order and results: `apply_order_v2.txt` / `apply_result_v2.txt`. **70 of 72 applied** (E1 via 3-way, merged clean). It does not include the I8 bundle, because the per-item patches are canonical.
- **Parse gate: 218 of 218 changed .gd files OK, 0 bad** (`parse_result_v2.txt`). All 36 changed .json files parse. The red control is the same as in v1 (Variant inference is caught).
- Stack: 272 files, +10,527/-156 (tip c166325c here).
- **Not applied, by design:**
  - G1 still conflicts with A6 (the same brains-off fix twice, see v1 below).
  - A5/G3 patch reach_build.py and I2 patches PLAY_SAFE.bat; neither file is in the git tree, so apply them in the build tools / bats folder.
  - **B7_wreckdig_pertype_gauge.diff** needs tests/v70wreckdig/test_wreckdig.gd from the stack-check wreckdig_v70 step (base d245499c), which is not in 8d973774. Apply it after wreckdig_v70.
  - B7_OPTION (data option, Costa's call) and E6 NOT_FOR_CUT were left out on purpose.

---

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
