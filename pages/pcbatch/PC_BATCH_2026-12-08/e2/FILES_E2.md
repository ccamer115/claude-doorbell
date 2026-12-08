# FILES: EDGECAPS_V68 E2 (the Trebuchet E2 interior)

Fiction: a video game. Hashes of every file: SHA256.txt (READY.txt is written last).

## For the PC
| path | what |
|---|---|
| APPLY_EDGECAPS_E2.md | fold steps (95d and ANVIL_c first), the 2-line aboard.gd hook, the collision json sha to check, the FOLD_LOG line |
| ROWS_E2.md | rows 31-33 (headless, bare mode) + optional 34-35 (desert), expected lines, the reds |
| NOTES_EDGECAPS_E2.md | what locks and why, the fix, the variants tried (12-sided posts lock, true cylinders do not), measured vs guessed, the logged set-downs |
| CHECKS.txt | every cloud check with its red and its log |
| EDGECAPS_V68_E2_edgecaps-v68-e2.handback.md | the hand-back |
| tree/fps/v68/edgecaps/edgecaps.gd | REPLACED (CRLF), a superset of ANVIL_c's: + walk_fix() and walk_caps() (diff: patches/edgecaps_anvil_c_to_e2.diff, additions only) |
| tree/data/v68/edgecaps/vulture_v68.json | NEW: the E2 walk-floor fixes (door plates split, slot fill, 9 cylinders r 0.04); source = the collision json sha |
| tree/tools/patch_aboard_edgecaps68.py | NEW: the 2-line hook in fps/v66/craftw1/aboard.gd (--check / --apply / --remove; diff: patches/aboard_hook_e2.diff) |
| tree/tests/v68/edgecaps/probe_e2_68.gd | NEW (CRLF): the probe, bare and desert modes |
| tree/tests/v68/edgecaps/e2_bare_game.gd, e2_fakecraft.gd | NEW (CRLF): the bare mode's flat ground and parked Vulture stand-in |
| tree/tests/v68/edgecaps/ptick.gd, ptbody.gd | NEW in the tree (CRLF): the player's tick and unstick gauge |
| patches/ | edgecaps_anvil_c_to_e2.diff, aboard_hook_e2.diff (LF view) |
| bat/ | 00b preflight, rows 31-35, 99b run-all (CRLF), preflight.ps1, run_row.ps1 (logs land in e2\logs) |

## Cloud evidence (not for the tree)
| path | what |
|---|---|
| cloud/README.txt | which log is which |
| cloud/probe_yaw/ | the probe at 24 headings: the delivered file on/off (cyl_*), the desert path, and the variants |
| cloud/logs/ | walk tests per arm (e2v2_*), the shipped-files run (e2probe_crlf_*), the patcher checks, the rebuild check, the outside sweep |
| cloud/labs/, cloud/inputs/ | the walk test's inputs and the builder's inputs |
| cloud/caps_variants/ | v1-v4 data files (not to be folded) |
| cloud/stub_game/ | the stub project the probe runs in |
| cloud_tests/ | e2walk.gd, edge_world.gd, ptick.gd, ptbody.gd and tools/ (e2_capfile.py rebuilds vulture_v68.json byte for byte) |
