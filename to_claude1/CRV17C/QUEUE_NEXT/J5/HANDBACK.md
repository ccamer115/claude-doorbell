# J5 hand-back: swreg expiry gate + expired / always-ON / control-arm lists (Fiction: a video game)

**Result:** `swreg.py check .` GREEN with the baseline; `--strict` RED 437 (the honest number: expired demo-path entries with no
written extension); selftest PASS with 5 new reds seen failing. Lists written; nothing folded, nothing deleted (rule 14).
Diff: `J5_on_v7b.diff` (base v7b b41d8750, commit 2b43ff9c), sha256 `73435793b5fff1e5946c05b7b5115ab49efc49c7368f4e0de35f8b276ada1e46`. Files: tools/v70/swreg/swreg.py (+288/-5: 5 lines
changed in place, none removed), tools/v70/swreg/swlists.py (new), tools/v70/swreg/expired_baseline.tsv (new, 758 rows),
docs/v70_architecture.md (2 lines). data/v70/swreg.json NOT edited (schema fields are optional). `git apply --check` on b41d8750: OK.

## Counts (measured, commands in README.md)
- Expired 758 = 690 switches + 68 control arms (+0 code). On the demo path 437 (switches 380, controls 57). Actions: fold ON 621,
  extend+date 2027-01-09 79, remove dead arm 58.
- Always-ON 984: 4 set off by SURVIVAL_JOIN.bat (not folded), 980 fold rows in 21 batches (B01 17 already-folded; B02-B10 303 off-demo;
  B11-B13 99 demo-hop; B14-B21 305 demo-root) + HOLD 256 (PLAY_SAFE off lines: demo-night fallback). 664 read a missing key as OFF
  (fold in code first), 88 missing-ON (rmflag trap class). Golden risk: high 0, medium 674, low 306.
- Control arms: 291 lines, 145 files, 125 names; 127 env reads + 1 code use. Proposed: 96 move behind a test-only check (exported build
  ignores unless REACH_DEV_CONTROLS=on, the fps/v70/survctl gate), 31 the same + listed for removal (no tests/ file names them), 1 keep
  (surv.gd:161 already gated). 5 names not in the register (swreg's scan misses them): REACH_DETERM_CONTROL_REST (fps/v63/determ/hitrig.gd),
  REACH_FEELMIX_CONTROL_LEAK, REACH_FABLE_CONTROL, REACH_J50_CONTROL, REACH_PLASMA_R3_CONTROL (outside fps/client/sim or a `_CONTROL_<x>` name).

## Red / pass lines (this tree)
```
SWREG 1027 switches (984 ON in every file), 120 control arms; registered 1027 + 120 + 3 code
SWREG 758 entries EXPIRED at v70 (fold/retire decision due; listed by `expired`)
SWREG EXPIRY today 2026-12-15 current v70: 758 expired, 437 on the demo path with no written extension, 0 extended, 437 grandfathered by tools/v70/swreg/expired_baseline.tsv
SWREG RESULT GREEN
exit=0
--- --strict
SWREG 1027 switches (984 ON in every file), 120 control arms; registered 1027 + 120 + 3 code
SWREG 758 entries EXPIRED at v70 (fold/retire decision due; listed by `expired`)
SWREG EXPIRY today 2026-12-15 current v70: 758 expired, 437 on the demo path with no written extension, 0 extended, 0 grandfathered by - (--strict: baseline ignored)
SWREG ... 377 more RED expiry lines (same kind)
SWREG EXPIRY RED 437
SWREG RESULT RED
exit=1 (+ 60 RED rows shown, 377 more)
first RED row: SWREG RED expired demo-path entry: switch aggro_air_v66 (expires v69 <= v70; reader fps/v66/aggro/aggro.gd [root]; owner Claude1 (PM; default owner, reassign when the lane is known)) -- fold it, or write "expiry_ext" + "expiry_reason"
--- real-tree red controls
baseline minus aggro_air_v66  -> SWREG RED expired demo-path entry: switch aggro_air_v66 ... / SWREG RESULT RED
baseline plus fake riderlos_v70 row -> SWREG RED baseline row not real: switches riderlos_v70 is not expired (expires v73) / RED
--- selftest
SWREG SELFTEST registered tree -> GREEN (want GREEN)
SWREG SELFTEST dummy switch with no entry -> RED (want RED)
SWREG SELFTEST new control arm with no entry -> RED (want RED)
SWREG SELFTEST REACH_SWREG_V70=off with the same gap -> exit 0 (the red control: not enforced)
SWREG SELFTEST expired list names alpha_v70 -> PASS
SWREG SELFTEST planted expired demo-path entry, no baseline -> RED (want RED)
SWREG SELFTEST same entry in the baseline -> GREEN (want GREEN)
SWREG SELFTEST same entry, --strict (baseline ignored) -> RED (want RED)
SWREG SELFTEST baseline row for an entry not in the register -> RED (want RED)
SWREG SELFTEST written extension to 2027-01-09, --strict -> GREEN (want GREEN)
SWREG SELFTEST same extension, today 2027-01-10 (ran out) -> RED (want RED)
SWREG SELFTEST expired entry read only off the demo path (sim/space) -> GREEN (want GREEN: listed, not enforced)
SWREG SELFTEST PASS
exit=0
--- other gates that read swreg.json / import swreg.py (unchanged results)
tools/v70/swdoc/swdoc.py selftest exit=0 :: SWDOC selftest PASS bad=0
tools/v70/hdr/v70hdr.py selftest exit=0 :: HDR selftest missing->1 fresh->0 flipped->1 (want 1 0 1): PASS
tools/v70/exledger/exledger.py check exit=0 :: EXLEDGER GREEN 511 entries, 0 flagged
tools/v70/covmap/covmap.py check . exit=0 :: COVMAP GREEN 260 switches, 228 files, 0 red
tools/v70/comdrift/comdrift.py exit=0 :: COMDRIFT PASS 0 rows (none; switches 1026, onclaim report 3, opt-outs 1)
tools/v70/gaugecov/gaugecov.py exit=0 :: GAUGECOV PASS 0 rows (none; judged 240 = ON since cb14c736 or carrying gauge/red, ok 240, baseline exempt 746)
tools/v70/rmflag/rmflag_gate.py exit=0 :: RMFLAG RESULT PASS

[exited with code 0]
```

## Owed
- **Costa OK on the lists** (EXPIRED.tsv actions, ALWAYS_ON_FOLD_PLAN.tsv batches + HOLD, CONTROL_ARMS.tsv actions). No fold, removal
  or arm move happens before it (rule 14).
- After the OK: written extensions (`expiry_ext` + `expiry_reason`) for the 79 extend rows, then drop their baseline rows (the gate
  is RED on a stale row, so the baseline only shrinks).
- swreg's own control-arm scan (fps/client/sim, `_CONTROL\b`) misses the 5 names above: widen it + register them (would turn `check`
  RED until registered; not done here).
- `fps/tests/` ships (export exclude_filter has tests/* but not fps/tests/*): ruling owed.
- exledger does not yet read expired_baseline.tsv as an exemption source (optional).
- FPS goldens / space goldens / Godot playsafe runtime not run here (no change to game code or data in this diff).
