# CRV17C N1b: CUT ADD-ONS PACK, apply order (one page). N1b (19:10Z) REPLACES N1 v1

Base: 8d973774 + I5 v3 (61f92b37, untouched) + main 895bbfae. Cloud, headless; no Windows binaries.

## Apply, in this order
1. `STACK_all_v3_on_8d973774.diff` (I5 v3, sha 61f92b37), as already landed.
2. `8d973774_to_895bbfae.diff` (main 895bbfae).
3. **`N1b_cut_addons_drivewall2_on_v3_main895bbfae.diff`** (this pack, sha 96c6a9f2; it holds everything in N1 v1 plus drivewall2, so do NOT also apply N1 v1 or M8's own diff). `git apply` from the repo root.
4. Run `godot --headless --import` once, because the pack adds class files.
5. Bats: replace PLAY_SAFE.bat with `PLAY_SAFE_N1b.bat` (CRLF, sha abcec433). The same change as a diff against I2's PLAY_SAFE_fixed.bat is `PLAY_SAFE_N1b_add7_vs_I2.diff`. If the PC's PLAY_SAFE already has K10's 4 lines, add only the 3 N1b lines (tokenkick, ctlrole, drivewall2).

## What the pack holds (each switch ON in data, except poolwarm)
| item | switch | data | what it does | PLAY_SAFE |
|---|---|---|---|---|
| J9 | tokenkick_v70 | data/v70/tokenkick.json ON | a rejoin with the same machine token kicks the silent stale twin (early-kill bug: a new body and the name "Friend 2") | REACH_TOKENKICK_V70=off |
| K5 | ctlrole_v70 | data/v70/ctlrole.json ON | the host ignores a joiner's T_WELCOME / T_ROSTER / T_REFUSE (a joiner's ROSTER wiped the host roster; its REFUSE stopped the host) | REACH_CTLROLE_V70=off |
| item 10 (CRVB 10) | poolwarm_v70 | crv17b_c2.json **false** | light-pool warm copies; OFF until the laptop count. The item 10 choice was taken, so do **NOT** also apply J4_drop_poolwarm (item 10 OR J4, never both) | REACH_POOLWARM_V70=off (kept) |
| M8 E1 fix | drivewall2_v70 | data/v70/drivewall2.json ON | a refused joiner drive state re-anchors on the host copy only if that copy did not cross the world (M8 pkg, sha ec95c482, applied unchanged) | REACH_DRIVEWALL2_V70=off |

PLAY_SAFE lines merged: K10's 4 and K2's 4 are the **same 4** (SHELLAIR, JETKEEP, DBSTALL50, CRV17C_F6_SWEEPFAST), plus tokenkick, ctlrole and drivewall2 = **7 new lines**. Poolwarm's line was already there.

## Gates: run_all_gates.sh (J4) on the combination = ALLGATES PASS (N1b, logs_N1b/)
APPLY PASS (v3 + main + N1b + I3 gate tool = the tree) | PARSE PASS 0 bad of 242 | OPCLASH PASS (wire ids 34, surv ops 12) | ENVGATE PASS (0 fails, 2 old warns) | PLAYSAFE GREEN 58 switches, 0 failing, 0 missing; every switch probed reads back OFF under PLAY_SAFE | OFFDRILL MISSING (no J1 drill, allowed).
Red: the same gate with K10's bat (no N1 lines) = PLAYSAFE RED, 2 missing (tokenkick, ctlrole), exit 1.
Stack list: `stack_N1b.txt` (I3 envgate is in the list only as gate tooling, not part of the cut). Logs: logs/.

## Gauges already seen (in J9/K5/I10 folders)
J9 pair: early kill BUG on v3, fix PASS, red FAIL. K5 fuzz: PASS both sides, red FAIL on types 3 and 7. Item 10: ON PASS 8 copies, default-off red FAIL. drivewall2: M8/pkg gauge. J9 pair with M8 on top: M8/pkg/J9_RESULT.txt (still RUNNING at 19:10Z).
