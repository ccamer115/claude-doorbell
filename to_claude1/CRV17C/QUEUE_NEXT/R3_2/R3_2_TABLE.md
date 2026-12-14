# R3_2 test honesty table (tests/v70*, 128 folders, main fec5a422 + R2I fixes)

Assert = a FAIL verdict makes the process exit non-zero. Red = an arm that turns the work off / breaks it and must FAIL.
Scan: 128 folders; after this fix 123 have an exit-code assert and a printed verdict; the rest are below.

## Fixed here (21 tests: FAIL was printed but the run exited 0)
| test | was | now | proof |
|---|---|---|---|
| 16 SceneTree tests (aatgt, bastion, driveseq, drivetop, joinhit, lowfly trblow, mon5 hoverbob/padaudit/padwalk/padzfight/rampwall/stormvol, noguns, splashhit, survremote, vsync) | quit(0) after the verdict | quit(0 if COND else 1), COND = the verdict's own condition (existing CRV17C G2 fixer, tests/v70testexit/lint_exit.py --fix) | lint_exit: 16 left -> PASS 0 left; noguns ON exit 0, REACH_SURVNET_NOGUNS_V70=off exit 1 |
| v70ff3m/g_ff3m.gd | quit(0) on every arm | exit 1 if legit_bad, attacks_through or ruling_missing > 0 | fix arm exit 0; on (ff3mfix off = red) exit 1; off exit 1 |
| v70flyhitch/ri_flyhitch.gd | exit = base fly-in row only | a pairs FAIL also exits 1 | ON exit 0 (165 pairs); --control=sweep exit 1 (110,309 pairs). Note: in this red the base fly-in row failed too, so it exited 1 before the fix as well; the fix matters when the base row passes and only pairs fail |
| v70cuthitch/ri_cuthitch.gd | same as flyhitch | same fix | not run in cloud this pass (same code path as flyhitch) |
| v70stormwarm/ri_stormwarm.gd | _process return true = exit 0 always | quit(0 if ok else 1) | ON exit 0; OFF also PASSES in cloud (headless has no GPU program builds): its red is PC-only, see below |
| v70tankfp/run.sh | exit = grep's (0 when any line matched) | exit = the probe's | sh -n OK; needs the Rhino glb to run |

## Still without an assert or a red (not fixed: reason)
| folder | assert | red | why / what would settle it |
|---|---|---|---|
| v70ff1 (ff1_gauge.gd) | no (readout, quit(0)) | arms on/fix/off compared by the reader | a red-team readout of EE1: legit_cut per arm; making it pass/fail needs the owner to say which arm must be 0 |
| v70stormwarm | yes (now) | red does not fail in cloud | warm cost is GPU program builds; the red needs the PC/laptop frame row |
| v70rejoin (j9_pair) | yes | no switch-off arm | proposed red: REACH_HELDTOKEN_V70=off must FAIL SAME-BODY |
| v70navcheck (nav_walk.gd) | yes | none in the script | AA1 tool: its red is the arm comparison in nav_check.sh (OFF arm reproduces R1V3 12/16) |
| v70corrloss, v70z1, v70testexit | yes | yes, written in the header (CORR_DROP=all; unpatched posts_r7; old tree 51 rows) | scanner missed the wording; fine |
| v70errpath (scan_errpath.py) | yes (exit 1 on flags) | no planted red | proposed: run it on a diff with one planted get_node( in net code |
| v70hostbench, v70aibench | bench (numbers) | ON vs SAFE arms | benches, not tests: no verdict by design |
| tests/v70 (probe_bastion_frame, probe_landednull) | exits | red mentioned only as "red before" | owner to add an off arm |
