# R2N hangar_twice (HANGTWICE): handback

Ruling: Claude1, 16:50Z, 14 Dec 2026. The "build the hangar twice" check from the retired SAMEHANGAR gauge (its REBUILD arm) comes back as a TEST-ONLY gauge, stacked on tier 2b, with a red that fails on purpose.
Machine: cloud, Godot 4.7.2 headless. Tree `/root/w/hang2` (a copy of `/root/w/r2n2` = tier 2b commit 09c1cbbc). Nothing committed or pushed. Work ran 18:2xZ to 18:34Z (times from `date -u`).

**Verdict: DONE.** The gauge is green. Both planted reds go red, in one process and across two processes. CI rows were added (simple).

## 1. The diff
- `hangar_twice_on_tier2b_fec5a422.diff`: sha256 `9256591970fb18e1fa495f155e55db1b14a28c7e5576bdb4278612a82f9f0a28`. A `.sha256` file is beside it.
- Scope (`grep '^diff --git'`): `ci/core_sections_v551.txt`, `ci/verify.sh`, `tests/v70r2n/hangar_twice.gd` (new). No game code changes. No `.uid` is included: running with `--script` does not make one, and tier 2's `tier2_gauge.gd.uid` is also untracked.
- `git apply --check` is clean on a fresh worktree of 09c1cbbc (the tier 2b tree).

## 2. The gauge: tests/v70r2n/hangar_twice.gd
- **What it builds.** The r7 Spirit hangar: R23's real scene through `tests/merge02/lib.gd`, which calls the one entry `fps/v59/onebuilder/onebuilder.gd` (caller `ship_builder`). This is the same path as SAMEHANGAR's REBUILD and the tier-2b `scene_dump.gd` probe.
- **What it dumps.** `tests/v59/l4b/hangar_dump.gd` rows: every static body with its shapes, layers and transform; every mesh, label and light; the environment; mouths, doors and craft stands; requisition pads, consoles and spawn poses; the soldiers' grid (cells and a hash).
- **How it compares.** It builds the hangar, frees it, builds it again in the same process, and compares the two dumps with `Dump.compare` (within 1 mm). It also prints whether the two dumps are byte-identical.
- **Arms:**
  - `HANGTWICE-ROWS`: each build dumped more than 100 rows.
  - `HANGTWICE-ENTRY`: each build added a `ship_builder` call to the one entry's tally.
  - `HANGTWICE-SAME`: the two builds match.
  - `HANGTWICE-2PROC`: the two-process mode (below).
  - Verdict line: `HANGTWICE: PASS|FAIL`.
- **Two-process mode.** `--only=1 --out=a.txt`, then `--only=2 [--control=..] --out=b.txt`, then `--compare=a.txt,b.txt`. This mode has no CI row.
- **Controls.** Each one is planted only in the second build's data, in memory; nothing is written to disk. Set it with `--control=<name>` or env `HANGTWICE_CONTROL=<name>`.
  - `add`: one solid 2 x 2 x 2 m box is appended to the r7 scene document's `boxes`, at stage world, so one more body and one more mesh are built.
  - `shift`: one r7 piece moves 1 m along x. The piece is the closure wall `cl_void_7`, built by the document's `r7_closures` row; it is moved in `data/v61/r7/closures.json` as cached by the r7 loader.
  - The control verdict is `RED (expected)` only when SAME or 2PROC is red **and** ROWS and ENTRY stay green. The run exits 0 when the control went red and 1 when it stayed blind.
  - A first try at `shift` (moving the Seraph's stand row) was **blind in the cloud**: the parked craft did not move in the dump. So it was replaced by the closure piece.

## 3. Results (measured; logs in `logs/`)
| run | result | log |
|---|---|---|
| ON green (one process) | `HANGTWICE: PASS`, rc 0. 2762 vs 2762 rows, 0 differences, byte-identical. Entry calls 1 and 1. | on_green.log |
| red `--control=add` | SAME red: `COUNT body ... box:2,2,2 : 0 vs 1` and `COUNT mesh ... ff00ff : 0 vs 1`. `HANGTWICE CONTROL add: RED (expected)`, rc 0. | red_add.log |
| red `--control=shift` | SAME red: `MOVED body/mesh ... worst 1.0000 m` (cl_void_7, 885.2 -> 886.2). `RED (expected)`, rc 0. | red_shift.log |
| 2 processes, green | `HANGTWICE-2PROC: PASS`: 0 differences, byte-identical. | 2proc_arm1/arm2/green.log |
| 2 processes, red add (planted in process 2) | 2PROC red: the same 2 COUNT rows. `RED (expected)`. | 2proc_arm2_add.log, 2proc_red_add.log |
| tier 2 gauge after the CI rows | `R2NT2: PASS (48 pass, 0 fail)`. The CI-SAMEHANGAR arm is still green: the new rows are named HANGTWICE. | tier2_gauge_after.log |
- **Dump hashes** (`logs/dump_sha256.txt`):
  - Every green dump (in-process builds 1 and 2, and both process arms) has sha256 `b8e5c577c9b4...`. That is the same hangar hash tier 2b measured before and after the fold.
  - The planted-box dump is `134a4e6c...`.
- **The first try** at the `shift` control (the stand row) was blind, as section 2 says. Its log was overwritten by the rerun.

## 4. CI rows (added; this was simple)
- **ci/verify.sh**, right after `ONEBUILDER-OFF`, where SAMEHANGAR's rows were:
  - a 3-line comment;
  - `check "HANGTWICE ..." "HANGTWICE:"`;
  - `selftest_arm2_ff "HANGTWICE-ADD" ... "--control=add" "HANGTWICE-SAME"`;
  - `selftest_arm2_ff "HANGTWICE-SHIFT" ... "--control=shift" "HANGTWICE-SAME"`.
  - `bash -n` passes.
- **ci/core_sections_v551.txt**, after `ONEBUILDER-OFF*`: `L|check|HANGTWICE  *`, `L|control|HANGTWICE-ADD*`, `L|control|HANGTWICE-SHIFT*`.
- **Not run through the verify.sh harness in the cloud.**
  - `VERIFY_SECTIONS_ONLY='^HANGTWICE'` dealt the 3 sections, so the rows are registered. But it stopped with "the shared Godot lock could not be taken", because another session's Godot was running (log: `verify_hangtwice.log`).
  - Instead, I ran the helpers' greps on the logs by hand: both controls match `\[FAIL\] +(HANGTWICE-SAME)( |$)`, and the green log has the `HANGTWICE:` needle.
  - In the cloud the `check` row would still be red: the cloud has no hull or craft art, so the green log carries about 1090 `SCRIPT ERROR` lines (null `instantiate`), and `check` fails on any of them. Those are the same art errors every hangar gauge shows here.
- No PASS ledger rows were added. docs/notes/verify_ledger_core.tsv is docs and was not touched.

## 5. PC owed
1. Apply tier 1, then tier 2 + 2b, then this diff.
2. Run `ci/verify.sh` with `VERIFY_SECTIONS_ONLY='^HANGTWICE'`. Expect all 3 rows green: the check passes, and both controls are caught on HANGTWICE-SAME. This also confirms the dump is still byte-identical with the real r7 art loaded (the cloud dump has no art meshes).
3. Optional: a 2PROC CI row. It would be a small function like the old `samehangar_2proc`. It was left out to keep the CI change small.
