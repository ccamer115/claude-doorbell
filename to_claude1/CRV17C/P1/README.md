# CRV17C P1: CUT-LANDED automation (final_pass.sh + make_playsafe.py + check_names.py). Claude2, cloud, 13 Dec 2026. Fiction: a video game.
Tooling only, read-only on the tree, no game change. This thread runs it itself on the CUT LANDED pass.

## Run
```
GODOT=<godot> bash final_pass.sh --tree <PC cut tree, stack committed> --bats <folder with the cut's PLAY_SAFE.bat> \
    [--base <base commit> --stack <list: one diff per line, apply order>] [--docs "<a.md> <b.md>"] [--skip-gates] [--logs DIR]
```
- (a) **GATES**: J4's run_all_gates.sh (a copy is here, with gates/), run with --allow-missing: APPLY PARSE OPCLASH ENVGATE PLAYSAFE OFFDRILL. Takes about 12-15 min in the cloud. `--skip-gates` runs only (b) and (c), in about 2 s.
- (b) **PSGEN**: make_playsafe.py rebuilds the PLAY_SAFE off lines from the tree and diffs them against the cut's PLAY_SAFE.bat.
  - Switches: every `flags` key in data/v70/*.json, plus any *_v70 flag key elsewhere in data/ (cutsync, edgecapsbuilt).
  - Env name: REACH_<KEY>. The reader is checked statically: the env literal is in game code, or a game .gd that names the json composes `"REACH_" +`.
  - Verdicts:
    - OK (the bat sets it off)
    - OK_DEFAULT_OFF (the data default is false, so no line is needed, e.g. buyold_v70; n18_v70 when present)
    - EXEMPT_OK (brainsafe_v70 must NOT be off; it makes PLAY_SAFE's brain-threads line work)
    - MISSING (RED)
    - NOREADER (RED: no env can turn it off)
    - EXEMPT_BAD (RED)
    - STRAY (RED: a `set "REACH_*_V70=off"` line that no code reads, i.e. a wrong or retired name)
  - The generated off lines are written to <logs>/PLAY_SAFE_generated.txt (CRLF), ready to paste.
- (c) **NAMES**: check_names.py takes every REACH_* named in the docs (default: L1 COSTA_PLAYER_NOTES_v3.md + O3 FIELD_GUIDE_6PM.md). Each must be a data flag of the tree (its default ON/OFF is printed) or an env read in game code.
- (d) One `FINALPASS` table, then `FINALPASS RESULT PASS|RED`. Exit 0 only if no row is RED.

## Gauge (cloud, tree = 8d973774 + I5 v3 + main 895bbfae + N1 + J8 + M4 respawnhold, files in gauge/)
| case | bat / doc | result |
|---|---|---|
| ok | N1's PLAY_SAFE_N1.bat + a respawnhold line; field guide without N18/WRECKDIG (not in this tree) | **PASS** (59 switches, 0 problems; 17 names, 0 unknown) |
| planted missing line | the same bat minus REACH_HELDTOKEN_V70 | **RED**: `heldtoken_v70 MISSING` |
| planted wrong switch name (doc) | guide with REACH_CAMCASTT_V70 | **RED**: `REACH_CAMCASTT_V70` unknown |
| planted stray bat line | bat + `set "REACH_CAMCASTT_V70=off"` | **RED**: `REACH_CAMCASTT_V70 STRAY` |
Real catches on today's files:
- I2's PLAY_SAFE_fixed.bat on v3 + main + N1: **RED, 6 MISSING**: crv17c_f6_sweepfast, dbstall50, jetkeep (J1), shellair (K10), tokenkick and ctlrole (N1). N1's PLAY_SAFE_N1.bat: PASS.
- With M4 applied (Monday): N1's bat is **RED, respawnhold_v70 MISSING**. M4's line is not in any PLAY_SAFE yet.
- The current field guide on this tree: REACH_N18_V70 and REACH_WRECKDIG_V70 are UNKNOWN. That is correct: they come with main be98dcaf and the 5 pm wreckdig cut, not v3. On the PC cut tree they must turn OK, which is the check for the CUT LANDED pass.
Full run with the gates on the same tree: see FULL_RUN.txt (added when it finishes).
