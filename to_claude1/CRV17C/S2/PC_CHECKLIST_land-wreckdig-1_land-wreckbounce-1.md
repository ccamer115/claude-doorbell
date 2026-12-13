# PC checklist: land-wreckdig-1 (wreckdig_v70) + land-wreckbounce-1 (B7 bounce sim). Cloud rehearsal 13 Dec ~19:30Z

Rehearsed on a clean tree: 8d973774 + I5 v3 (61f92b37) + main 895bbfae + N1 + N1b. N1b was stood in by my M8 package `CRV17C/M8/pkg/M8_drivewall2_v70_on_v3.diff` (ec95c482). If the real N1b differs, re-check step 1 only.
- Everything applied **clean, fuzz 0**. 0 parse errors.
- The wreckdig gauge passes ON and its red passes for all 12 craft types.
- The numbers below are exact cloud output. The gauge uses its own box model and forces "hard" ground at `--fixed-fps 60`, so the PC should print the **same numbers**. A difference beyond the 2nd decimal means the tree differs.

Fiction: a video game.

## Inputs (sha256, first 8)
| file | sha |
|---|---|
| `CRV17C/S2/S2_wreckdig_B7_on_v3_main_N1_N1b.diff` (route A: wreckdig + both B7 diffs as ONE git diff, made from the rehearsal tree) | 14e83234 |
| `STACK_CHECK/wreckdig_v70/wreckdig_v70/tools/patch_wreckdig_v70.py` (route B) | de189212 |
| `CRV17C/B7/B7_wreckdig_pertype_gauge.diff` (route B) | f8f1d729 |
| `CRV17C/B7/BOUNCE_SIM/B7_bounce_sim_on_v3_wreckdig.diff` (route B) | 293980a4 |
| `CRV17C/S2/PLAY_SAFE_S2.bat` (PLAY_SAFE_N1.bat + 2 lines, CRLF) | see SHA256.txt |

## Step 1: apply (pick ONE route)
**Route A (recommended, one diff):** from the tree root on top of v3 + main + N1 + N1b:
```
git apply --check -v S2_wreckdig_B7_on_v3_main_N1_N1b.diff
git apply -v S2_wreckdig_B7_on_v3_main_N1_N1b.diff
```
Expect these 6 lines, each "cleanly", and no "with fuzz" or "offset":
```
Applied patch data/v70/wreckdig.json cleanly.
Applied patch fps/v66/crash/mgr.gd cleanly.
Applied patch fps/v70/wreckdig/wreckdig.gd cleanly.
Applied patch tests/v70wreckdig/bounce_phys.gd cleanly.
Applied patch tests/v70wreckdig/stub_model.tscn cleanly.
Applied patch tests/v70wreckdig/test_wreckdig.gd cleanly.
```
(6 files changed, 627 insertions, 20 deletions.)

**Route B (the original pieces, same result):**
```
python tools/patch_wreckdig_v70.py <tree> --check   ->  WRECKDIG check OK (24 edits)
python tools/patch_wreckdig_v70.py <tree>           ->  WRECKDIG applied (24 edits + 4 files)
git apply -v B7_wreckdig_pertype_gauge.diff         ->  Applied patch tests/v70wreckdig/test_wreckdig.gd cleanly.
git apply -v B7_bounce_sim_on_v3_wreckdig.diff      ->  Applied patch data/v70/wreckdig.json cleanly.
                                                        Applied patch tests/v70wreckdig/bounce_phys.gd cleanly.
                                                        Applied patch tests/v70wreckdig/test_wreckdig.gd cleanly.
```
- The tool leaves `fps/v66/crash/mgr.gd.wreckdig_v70.bak`. Do **not** commit it.
- Do NOT delete `mgr.gd.allv67.bak`, which is tracked.
- Route A has no .bak.

## Step 2: bats
- Replace PLAY_SAFE.bat with `PLAY_SAFE_S2.bat`, or add these 3 lines right after `set "REACH_CTLROLE_V70=off"` (diff: PLAY_SAFE_S2_add2_vs_N1.diff):
```
rem CRV17C N1b (M8 drivewall2) + S2 landing (wreckdig_v70 + B7): PLAY_SAFE turns them off
set "REACH_DRIVEWALL2_V70=off"
set "REACH_WRECKDIG_V70=off"
```
- If the real N1b already added the drivewall2 line, add only the wreckdig line.
- Switch count: +1 (wreckdig_v70). Re-cut switch_count.json.

## Step 3: import + parse
- Run `godot --headless --path . --import` once. wreckdig.gd is new; it has no class_name, but run the import anyway.
- Then run `--check-only -s` on fps/v66/crash/mgr.gd, fps/v70/wreckdig/wreckdig.gd, tests/v70wreckdig/test_wreckdig.gd and tests/v70wreckdig/bounce_phys.gd. Expect no `Parse Error` / `SCRIPT ERROR` (cloud: all OK, logs/parse.log).

## Step 4: land-wreckdig-1 (gauge, one process per craft id; one process for many ids degrades after ~13 wrecks)
ON (data default), for each id in `pelican phantom spirit lich longsword gigas vulture sabre seraph banshee falcon hawk`:
```
godot --headless --fixed-fps 60 --path . --script res://tests/v70wreckdig/test_wreckdig.gd -- --want=on --ids=<id>
```
- Last line: `WRECKDIG: PASS`, exit 0.
- Expected `[INFO] WRECKDIG <id> <case> (<class>)` values. Every id in a class prints the same numbers:

| class (ids) | case | bounces | rebound m | rest s | slid m | dug m | skips |
|---|---|---|---|---|---|---|---|
| medium (pelican phantom spirit longsword gigas) | air | 0 | 0.26 | 6.35 | 160.0 | 0.6 | -1 |
| medium | fatal | 0 | 0.25 | 4.2 | 80.6 | 0.11 | -1 |
| medium | skid | 0 | 0.05 | 6.5 | 138.7 | 0.0 | 0 |
| large (lich vulture) | air | 0 | 0.26 | 4.7 | 109.6 | 0.9 | -1 |
| large | fatal | 0 | 0.25 | 2.12 | 35.0 | 0.15 | -1 |
| large | skid | 0 | 0.05 | 4.28 (vulture 4.27) | 85.9 (vulture 85.2) | 0.0 | 0 |
| small (sabre seraph banshee falcon hawk) | air | 1 | 0.83 | 6.7 | 179.0 | 0.3 | -1 |
| small | fatal | 0 | 0.25 | 5.23 | 106.1 | 0.08 | -1 |
| small | skid | 1 | **1.65** (B7: was 8.5-10.5) | 9.55 | 228.4 | 0.0 | 1 |

RED (`set REACH_WRECKDIG_V70=off`, then `... -- --want=off --ids=<id>`):
- Last line for medium/large: `WRECKDIG-RED: PASS (old bounce/skip seen with the switch off)`.
- Last line for small: the same plus `, incl. the small-craft skid rebound over 2.0 m)`. Exit 0.
- Red values:
  - medium: air 2 bounces / 7.25 m; fatal 7 / 16.42 m; skid 1 skip / 7.18 m.
  - large: air 2 / 7.25; fatal 6 / 16.42; skid 1 skip / 4.69.
  - small: air 2 / 7.25; fatal 7 / 16.42; skid 1 skip / **10.54 m**.

Per-id logs: logs/wreckdig/<id>_on.log and <id>_red.log. Summary table: logs/wd_table.txt.

## Step 5: land-wreckbounce-1 (the B7 small-craft number)
- This is the `skid small` row above: **1.65 m, 1 bounce, 1 skip** ON (limit SMALL_SKID_MAX_M 2.0) vs **10.54 m** red, for all 5 small ids. It passes as part of step 4's `WRECKDIG: PASS` line.
- Optional, test only: `godot --headless --path . --script res://tests/v70wreckdig/bounce_phys.gd` is B7's rigid-body check (B7 measured sand ~0.03-0.08 m, no hop; hard 1.1-1.5 m, one hop). It was not re-run in this rehearsal and it is not a gate.

## Step 6: what the cloud could not do (PC/laptop rows owed)
- Real art and the real desert ground. In the game, sand should give **no hop** for small craft (the crash manager never skips on sand). The gauge forces "hard" ground.
- Look row (Costa's window): shoot down 2-3 Cicadas/Spirits and a Banshee in the desert and film one landing. Expect no bounce, the hull dug in, still crouch-enterable, and no floating over dunes.
- Golden 6/6: expected unchanged (no golden reads crash wrecks).
- Two old unratified crash gauges change on purpose with the switch ON (see wreckdig APPLY.md): MOMENTUM-FATAL and WRECK-FALLS. Neither is in the golden set.

## Gates (J4 run_all_gates via P1 final_pass.sh) on the rehearsal tree
See FINAL_PASS.txt. Stack list: logs/stack_S2.txt (I3 envgate diff is gate tooling only, as in N1).
