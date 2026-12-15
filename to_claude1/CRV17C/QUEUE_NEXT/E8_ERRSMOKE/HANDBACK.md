# E8 (refill 15): ERRSMOKE, the smoke run now fails on new errors (Gemini CRV-03 area 15 "G19 smoke ignores R22 / push_error")
Base: PC main 9eafa8af (cloud tree /home/user/w/n9 = e7219965 + MAIN_e7219965_to_9eafa8af + cloud rig). Diff errsmoke_v70_on_9eafa8af.diff (sha 64c300b8, 6 files, tests only, git apply --check CLEAN on a fresh 9eafa8af export).

## What it is
- tests/v70errsmoke/errsmoke.py gate <log>: groups every ERROR / SCRIPT ERROR / USER ERROR by (kind, message with numbers blanked, first GDScript frame without line number).
  RED on any group not in the baseline (ratchet: fixing is free, adding is red), and RED if the run never printed its end line (crash/watchdog = partial list).
  WARNINGs are counted, never gated. Asset-only groups (missing glb/png/import/GDExtension) are listed apart, never gated.
- tests/v70errsmoke/errsmoke.sh <label> [plant]: 150 s headless survival (the R2D sweep, SURVIVAL_JOIN.bat env), then the gate. Exit = gate.
- tests/v70errsweep/{run.sh,sweep.gd,classify.py}: R2D's sweep, landed in the tree (it was only in the handover folder). sweep.gd gets ERRSMOKE_PLANT=1 = one planted push_error (the red).
- baseline_cloud.json: 18 groups, every one missing cloud art (rifle viewmodel nil, dropship/vehicle/turret glb nil, splat png) - the same sites R2D traced on fec5a422.
- Any smoke log works: the PC smoke (reach_build.py, outside git) can call `errsmoke.py gate <its log> --baseline baseline_pc.json`.

## Checks (measured, cloud, 150 s each)
- ON: run_on_150s.txt GREEN rc 0 (18 groups, 0 new; second independent run after the baseline was written).
- Red 1 planted error: run_red_planted_150s.txt RED rc 1 ("NEW 1 ERROR | ERRSMOKE planted red ... sweep.gd").
- Red 2 crash: same log with its end line removed -> RED rc 1 (gate_truncated_log.txt).
- Enforcement control: REACH_ERRSMOKE_V70=off on the red log prints RED but exits 0 (gate_red_log_env_off.txt).
- lint_skip on tests/v70errsmoke + v70errsweep: PASS 0 rows.
No game switch: tests/tools only, so there is no PLAY_SAFE line (the game never reads REACH_ERRSMOKE_V70).

## Owed
- PC row: run errsmoke.sh (or gate the G-cut smoke log) once with real art, write baseline_pc.json with `errsmoke.py write <log> --baseline tests/v70errsmoke/baseline_pc.json --reason "..."`, review each group (real errors on the PC = new reds), then wire `gate` into reach_build.py smoke (outside git).
- Cloud nil-art errors stop rifle.render_frame/tick early, so code after rifle.gd:96/294 is not exercised in the cloud (R2D limit).
