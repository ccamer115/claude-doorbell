# J5 fold plan for the always-ON switches (list only: nothing folded, nothing deleted; Costa OK owed per batch)

Fiction: a video game. Base v7b b41d8750 + J5 (2b43ff9c). Data: `ALWAYS_ON_FOLD_PLAN.tsv` (984 rows), made by
`python3 -I tools/v70/swreg/swlists.py . --out <dir> --playsafe PLAY_SAFE_cdd5b0f4_full.bat`.

## What is in the list
- 984 switches are ON in every data file (`swreg.py count`). 4 of them are set **off** by a repo launcher
  (`tools/buildloop/bats_lan/SURVIVAL_JOIN.bat`: hudcentre_v66, interpvis_v66, sightnative_v68, strike_v69): rows `NOT-ALWAYS-ON`, no fold
  until that launcher's choice is ruled. **980 fold rows.**
- Tiers (safest first), lanes kept together, batches of <= 40 (a tier's tail under 15 joins the batch before, so <= 55):

| batch | tier | rows | what |
|---|---|---|---|
| B01 | F0-already-folded | 17 | a loader `const FOLDED` table already holds them ON; the data key + env are dead text. Batch = drop the data key through rmflag only |
| B02-B10 | F2-off-demo | 303 | reader not on the demo path (strategy layer `sim/` `client/`, old lanes, `wfx01`). FPS goldens unaffected; space goldens apply |
| B11-B13 | F3-demo-hop | 99 | reader loaded by literal `res://` from a demo-root file |
| B14-B21 | F4-demo-root | 305 | reader in fps/systems/demo.gd, fps/merge02, fps/v58, v66, v67, v69, v70, native |
| HOLD | HOLD-demo-night | 256 | PLAY_SAFE sets them off: they stay switchable through 26 Dec (see below) |

## How one batch is folded (one diff per batch)
1. **Fold in code, never key-first.** For a switch read through a lane loader's `flag()`: add it to that loader's
   `const FOLDED := {"<name>": true}` (pattern: `fps/v66/bfflight/loader.gd:21`, Step 6d) so env and data no longer matter. Where the
   reader is a single `if X.flag(...)` in one file, inline the ON arm (the OFF arm stays in the file until Costa OKs its removal list;
   rule 14). Columns `missing_flag_reads_as` / `rmflag_trap`: 664 rows read a missing key as **OFF** (`.get(name, false)`): dropping
   the data key before the code fold would turn them OFF. 88 rows are read by a missing-flag-ON loader (the documented rmflag trap
   class: V58 loaders, hangar_v572, ...): for an ON switch key removal keeps it ON, but the name still goes into
   `data/v70/removed_flags.json` so rmflag guards it.
2. **Data key removal** is a second step in the same batch only after (1) is GREEN, and only via `removed_flags.json` (rmflag ledger).
3. **Gauges:** a gauge whose red arm is `REACH_<NAME>=off` loses that arm when the switch folds. Re-point it to the lane's
   `REACH_*_CONTROL` arm (CONTROL_ARMS.tsv) in the same diff, or the gauge passes for nothing.
4. **Register:** drop the swreg entry when the fold lands (`check` prints `note: entry ... no longer in the tree`), drop its baseline row
   (`check` is RED on a baseline row that is no longer real), regenerate `docs/v70_switches.md` (swdoc) and the v70 headers (v70hdr).

## Gates per batch (all must be GREEN; record each RESULT line in the batch hand-back)
| gate | command |
|---|---|
| register + expiry | `python3 -I tools/v70/swreg/swreg.py check .` and `selftest` |
| removed flags | `python3 -I tools/v70/rmflag/rmflag_gate.py` (+ `--control=reader`, `--control=data` must FAIL) |
| PLAY_SAFE | `python3 -I tools/v70/cut/playsafe_gate.py . PLAY_SAFE_<base>_full.bat` (a folded v70 switch's off line becomes dead: remove it from the bat in the same batch, or the gate/readers disagree) |
| dup keys / bat drift | `dupkeys.py`, `batenv.py check host|join <launcher bat>` |
| doc / headers | `swdoc.py check --playsafe <bat>`, `v70hdr.py check --playsafe <bat>` |
| coverage / drift | `covmap.py check .`, `comdrift.py`, `gaugecov.py`, `exledger.py check` |
| FPS goldens | `python tests/golden/run_golden.py check` - required for every F3/F4 batch and B01 (column golden_risk = medium); no number may move: data is already ON, so a moved number means the fold changed behaviour |
| space goldens | `godot --headless --script res://tools/headless_battle.gd` vs `tools/golden.txt` for every batch with a `sim/` or `client/` reader (golden_risk "space goldens") |
| lane gauges | the `gauge` of each switch in `data/v70/swreg.json` (240 entries carry one), ON PASS + red FAIL |

## What must stay switchable for the demo night (26 Dec 2026)
- **HOLD, 256 switches**: every always-ON switch that `PLAY_SAFE_cdd5b0f4_full.bat` sets `=off`. PLAY_SAFE is the one-launch fallback
  for the demo ("today's build with all new work off"); folding any of these removes that fallback for its feature. 174 of them are
  `fps/v70` (the newest work: the least soak time), 27 v68, 26 v66, 8 v69, 8 v67, rest older. Proposed: written extension
  `"expiry_ext": "2027-01-09", "expiry_reason": "PLAY_SAFE demo-night fallback; fold after 26 Dec"` for the expired ones, then fold in
  the first January batches.
- `brainsafe_v70` (B20) must stay ON and must NOT be off in PLAY_SAFE (playsafe_gate exemption): folding it ON is safe and keeps
  PLAY_SAFE's REACH_BRAINTHREADS_V66=off honest. `hitfill_v70` (B21) is data-only (R-T30-28): its fold is a data/code inline, no env.
- No golden pins any of the 980 off (`golden_risk` high = 0).
