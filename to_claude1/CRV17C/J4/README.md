# CRV17C J4: one-command cut gate runner (Claude2, cloud, 13 Dec 2026 ~18:05Z). Fiction: a video game. Tooling only.

## Result
`run_all_gates.sh` runs the 6 cut gates and prints one PASS/RED table. On the FINAL stack (8d973774 + I5 v3 + I3 envgate) it found **2 real cut problems**, both fixed here:
1. **PLAY_SAFE is missing 3 lines** (switches that landed after I2): `REACH_CRV17C_F6_SWEEPFAST=off`, `REACH_DBSTALL50_V70=off`, `REACH_JETKEEP_V70=off`. Without them PLAY_SAFE leaves F6, B5 stall50 and F11 jetkeep ON. Fixed in `PLAY_SAFE_v3.bat`.
2. **poolwarm_v70 is a dead flag** in data/v70/crv17b_c2.json. Its item (CRV17B 10) never landed, so nothing reads it, and PLAY_SAFE's `REACH_POOLWARM_V70=off` line does nothing. Fixed by `J4_drop_poolwarm_on_v3.diff` (one line in that json) and by dropping that bat line from `PLAY_SAFE_v3.bat`. If item 10 lands later, it adds the flag back with its own line.

With those two fixes the table is all PASS. J1 (OFFDRILL) is not delivered yet, so that row reads MISSING:

```
APPLY     PASS    4s  APPLY all clean, the result equals the cut tree
PARSE     PASS   72s  STACKPARSE PASS (0 bad of 223)
OPCLASH   PASS    1s  OPCLASH PASS wire ids 34, surv ops 12, net files 10
ENVGATE   PASS    6s  ENVGATE PASS scope=v70 ... fails=0 warns=2
PLAYSAFE  PASS   75s  PLAYSAFE RESULT GREEN: 53 switches, 0 failing, 0 missing PLAY_SAFE lines
OFFDRILL  MISSING 0s  no J1 drill
ALLGATES PASS (1 missing, allowed)      <- with --allow-missing; without it the run is RED until J1 lands
```

## Run it (PC)
```
GODOT=<godot exe> bash run_all_gates.sh --tree <cut tree, stack committed> --base <8d973774 sha> \
   --bats <the cut's bat folder with PLAY_SAFE.bat> --stack <list of diffs in apply order> [--j1 "<J1 drill cmd>"] [--allow-missing]
```
- Exit 0 = every row PASS. MISSING (no --stack, no J1 drill) counts as RED unless `--allow-missing` is given.
- Rows: **APPLY** (the stack list applies on a clean base worktree in order, with a 3-way fallback, and the result equals the cut tree's HEAD, *.uid and .godot ignored), **PARSE** (I5 stack_parse_gate.sh), **OPCLASH** (I4, tools/v70/cut/opclash.py), **ENVGATE** (I3, tools/v70/cut/envgate.py --scope v70 against the cut's bats), **PLAYSAFE** (I2 playsafe_gate.py: static check plus one Godot probe per switch, the other bats checked for STRAY offs), **OFFDRILL** (J1: `--j1 "<cmd>"`, env J1_DRILL, or tools/v70/cut/offdrill.sh in the tree. It gets TREE BASE BATS GODOT in its env and must exit 0).
- opclash.py and envgate.py come from the tree. playsafe_gate.py and stack_parse_gate.sh come from the tree's tools/v70/cut if they are there, else from `gates/` beside the script.
- Logs: one per row in `--logs` (default `<tree>/../gates_logs_<time>`).
- **Expected runtime:** cloud, 4 cores, tree already imported: about 2.5 min without J1 (APPLY 4 s, PARSE 70 s, OPCLASH 1 s, ENVGATE 6 s, PLAYSAFE 75 s). Add about 5 min if the tree was never imported (PARSE runs `--import` first). On the PC it runs under Git Bash; the J1 drill adds its own time.
- The cloud stack list I used is `stack_cloud.txt` (v3 + I3 + the poolwarm diff). On the PC, point it at the same diffs on its disk.

## Red control (seen failing)
I planted a commit with `var x := {}.get("a")` and used the sync PLAY_SAFE.bat. **ALLGATES RED (3 red)**: APPLY RED (the tree no longer equals base + stack), PARSE RED (1 bad: the planted file), PLAYSAFE RED (52 of 53 missing). Logs: `logs/run_red.txt`, `logs/red_*`. OPCLASH and ENVGATE each have their own reds in I4 and I3. Without `--allow-missing`, the MISSING J1 row alone also makes the run RED (first run on v3, `ALLGATES RED (2 red, 1 missing)`).

## Files
run_all_gates.sh, gates/ (playsafe_gate.py from I2, stack_parse_gate.sh from I5), stack_cloud.txt, PLAY_SAFE_v3.bat (CRLF; the sync PLAY_SAFE + I2 lines + the 3 new lines - poolwarm), J4_drop_poolwarm_on_v3.diff (small diff on top of v3), logs/, SHA256.txt.

## Update 18:25Z: poolwarm, use item 10 OR my diff, never both
CRV17B 10 (`10_poolwarm_v70_on_v3.diff`, 17:59Z) lands poolwarm's code with the flag **false** in data. **Apply either that diff or `J4_drop_poolwarm_on_v3.diff`, not both.** Item 10 is the better choice now that its code exists.
- Checked: v3 + I3 + item 10 (+ the J10 test-only gauge) gives **ALLGATES PASS** (APPLY, PARSE 227/227, OPCLASH, ENVGATE, PLAYSAFE 54/54 GREEN; J1 MISSING, allowed). Log: `logs/run_green_item10.txt`, list: `stack_item10.txt`.
- With item 10, use **`PLAY_SAFE_v3_item10.bat`**, which keeps `REACH_POOLWARM_V70=off`. The line is harmless while the flag is false, and it stays right if the data is ever flipped ON. With my drop diff instead, use `PLAY_SAFE_v3.bat` (no poolwarm line), or ENVGATE goes RED on the dead line.
- The runner now resolves a relative `--stack` path (run_all_gates.sh re-copied). It also caught that the J10 gauge files were in the tree but not in the list ("TREE DIFFERS"). That is the APPLY row doing its job.
