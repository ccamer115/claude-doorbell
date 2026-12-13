# CRV17C I3: env-name typo gate. The V70 scope is clean; the whole tree has 5 dead bat lines and 2 dead data flags.

## How to apply
Base: 8d973774 plus the CRV17 stack. The diff adds two new files: `tools/v70/cut/envgate.py` and `tests/crv17c/i3_envgate.py`. No game code changes.

## The gate
`python3 tools/v70/cut/envgate.py --root <tree> --bats <bat files or folders> [--scope v70|all]`. Exit 1 means a FAIL row.

What counts as read by code:
- a literal `REACH_X` in a .gd;
- a switch read by name (`.on("x")`, `.flag("x")`, `crv.on("x")`, a quoted name that equals a data flag);
- a prefix read such as `"REACH_DESLIGHT_" + key`, which covers every bat name under that prefix;
- a flag named as a string in a data row (`"flag": "buyold_v70"`).

What counts as data: every key of a `flags` dict in data/**/*.json. Bats: every `set REACH_X=` / `export` line.

Findings:

| Row | Means |
|---|---|
| **FAIL bat_unknown** | A bat sets a name nothing reads. Shows the nearest code name, to catch typos. |
| **FAIL flag_unread** | A data flag nothing reads, so it switches nothing. |
| WARN code_only | Env-only switches. Listed, not failing. |

`*_CONTROL` and REACH_TEST*/GOLDEN* names are exempt.
Default scope: `*_V70` plus `crv*`.
Red: `REACH_CRV17C_I3_ENVGATE=off`, which prints nothing and exits 0.

## Gauge: tests/crv17c/i3_envgate.py (exit 0 = PASS)
The gauge builds two tiny trees: a clean one, and one with a bat typo `REACH_AA_V70` and an unread flag `d_v70`.
- ON: clean PASS. The bad tree FAILs with exactly those 2 rows, and the typo row names `REACH_A_V70` as nearest. **PASS** (`i3_on.txt`).
- Red off: the bad tree passes. **FAIL** (`i3_red_off.txt`).

## Results on this tree (8d973774 + CRV17 stack), with the only bat in git (tools/buildloop/bats_lan/SURVIVAL_JOIN.bat)
**Scope v70: PASS.** 0 fails (`envgate_v70_main.txt`). PLAY_SAFE.bat and the other PC bats are not in the cloud, so the PC should run it with `--bats <the cut's bat folder>`.

**Scope all: 7 FAIL** (`envgate_all_main.txt`). I checked each one by code read; all are real:

| Name | Where | Fact |
|---|---|---|
| REACH_S4GTURRETS_V67=off | SURVIVAL_JOIN.bat | Switch retired 12 Dec (s4g.gd:13, "plain code"). **This bat line looks like it turns the base turrets off on the joiner, but it does nothing.** |
| REACH_SOLDIERTIER_V68=off | SURVIVAL_JOIN.bat | The name is nowhere in code. Inert. |
| REACH_DBSLIDE_V68=on | SURVIVAL_JOIN.bat | dbslide.gd `on()` returns true (folded). Inert. |
| REACH_GROUNDSTAMP_V66=on | SURVIVAL_JOIN.bat | Folded into plain code. Inert. |
| REACH_ELEPHANTDECK_V66=on | SURVIVAL_JOIN.bat | The name is nowhere in code. Inert. |
| hovertrim_v68 (data/v68/hovertrim.json flags) | data | hovertrim.gd `on()` returns true ("Step 6d: flight switches folded"). The data flag and any env do nothing. |
| tilefast_v66 (data/v66/drawmerge/livemerge.json) | data | Plain code since 12 Dec. The flag does nothing. |

I did not edit the bats or the data: PC/F-lanes own them. **Suggested:** drop the 5 bat lines and the 2 flags, or mark them retired, so nobody relies on them, PLAY_SAFE included.

WARN code_only: 564 rows in scope all, mostly old 2D-client and test env. They are listed in the file and need no action.
