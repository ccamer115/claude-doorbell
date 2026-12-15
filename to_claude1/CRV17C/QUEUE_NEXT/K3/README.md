# K3 (refill 21): 3 cheap CRV-05 point moves, with gates. Lists only, no deletes.
Tree: v7b + longrun + fixedgun + swread (4c4b0c66). Diff: K3_gates_on_v7b_swread.diff (tools only, no game code, no PLAY_SAFE line needed).
Each gate: `python3 -I tools/v70/<gate>/<gate>.py check .` (GREEN now), `selftest` (PASS), off switch env REACH_<GATE>_GATE=off.

| area | move | gate | numbers | red seen |
|---|---|---|---|---|
| Dead code | reachability map of every .gd/.tscn/.tres from the demo scene + autoloads (and client/app.tscn) | deadfiles | 1768 files: DEMO 1647, APPONLY 0, UNREACHED 66 (14,543 lines), TESTONLY 48 (5,083), DEAD 7 (233) | planted orphan .gd -> RED new DEAD |
| Code craft | count switch-reader copies not using SwReadV70.flag | swcopy | 205 copies / 199 files before J6 -> 109 / 106 now; 93 files use SwReadV70 | planted on() copy -> RED |
| Architecture | map of per-version lane hooks inside the 9 frame-loop routines (demo, combat, director, soldier, world, surv, vehnet) | godhook | 84 hooks; biggest director.step 26, soldier.tick 19, demo._physics_process 18, combat.tick 14 | +1 line in director.step -> RED |

Lists for Costa (Rule 14, OK needed before any delete or move):
- DEADFILES_LIST.tsv: class, path, lines, reason (who links it, or nobody). DEAD/TESTONLY = delete candidates; UNREACHED = check first (some are dev tools).
- SWCOPY_LIST.tsv: file, function, line: the 109 readers still to move to SwReadV70.flag (J6 pattern, keep "REACH_X" literal).
- GODHOOK_MAP.tsv: routine, lane, hook line: candidates to move behind one per-lane tick call.
Build/upkeep: covered by the three gates themselves (baseline.tsv per gate; new growth goes RED in the cut gates).
Points: guessed, not measured (no reviewer rerun).
