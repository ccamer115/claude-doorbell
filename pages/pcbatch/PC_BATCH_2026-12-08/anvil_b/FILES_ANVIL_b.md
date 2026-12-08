# FILES: EDGECAPS_V68 ANVIL_b

Fiction: a video game. Hashes of every file: SHA256.txt (READY.txt is written last).

## For the PC
| path | what |
|---|---|
| APPLY_EDGECAPS_ANVIL_b.md | fold steps (2 files if ANVIL is folded; else the 4 tree files + the hook) |
| ROWS_ANVIL_b.md | rows 25-27 (replace ANVIL's rows 22-24), expected lines, the red |
| NOTES_EDGECAPS_ANVIL_b.md | why the rail posts went, the walk-ups, walkway decks (flagged), crew treads, measured vs guessed |
| CHECKS.txt | every cloud check with its log |
| EDGECAPS_V68_ANVIL_b_edgecaps-v68-anvil-b.handback.md | the hand-back |
| tree/data/v68/edgecaps/anvil_v68.json | REPLACED: 37 caps (287 shapes), plus `railend_probes` (probe only) |
| tree/tests/v68/edgecaps/probe_anvil68.gd | REPLACED (CRLF): + DECK, ALONG, RAILEND checks |
| tree/fps/v68/edgecaps/edgecaps.gd | the loader, identical to ANVIL (CRLF) |
| tree/tools/patch_anvil_edgecaps68.py | the hook patcher, identical to ANVIL |
| patches/probe_anvil68_anvil_to_b.diff | the probe's changes vs ANVIL (LF view) |
| bat/ | 00a preflight, rows 25-27, 99a run-all (CRLF), preflight.ps1, run_row.ps1 (the 95d runner, logs in anvil_b\logs) |

## Cloud evidence (not for the tree)
| path | what |
|---|---|
| cloud/dwz_*.log | deckwalk (UP/DOWN/ALONG), box arm, real unstick: off (red), bf (ANVIL_b), box (upright sides, red), posts (rail posts kept, red) |
| cloud/dws_offm.log, dws_bfm.log | deckwalk merged arm, caps off and ANVIL_b (walk paths from the b2 list: the end walk paths run 0.3 m further; the caps are ANVIL_b's) |
| cloud/dwa_off.log, dwg_*.log, dwf_on*.log | the end walk-up trim study (earlier deckwalk without the fair-start check; dwg adds the 8-direction probe of stopped bodies) |
| cloud/capgap_*.log | gap check: ANVIL's caps (red, 546) and ANVIL_b (0) |
| cloud/app_bf_off.log, app_bfm_off.log | walk-in on the caps-off poses (59 box, 35 merged) with ANVIL_b |
| cloud/sw_bf*.log, lw_bf*.log, app_bf*_pf2.log | caps-on sweep, lockwalk confirm and walk-in, box and merged |
| cloud/climb_bf*.log | stair climb, box and merged |
| cloud/anvb68_stub_*.log | the PC probe on the cloud stub game: on, merged, off (red), boxsides (red) |
| cloud/caps_variants/ | the two red caps files (rail posts kept; upright walk-up sides) |
| cloud_tests/*.gd | deckwalk.gd (new), whyblock.gd, anvil_world.gd, anvil_dump.gd, anvil_climb.gd, edge_sweep.gd, lockwalk.gd, ptick.gd, ptbody.gd |
| cloud_tests/tools/ | anvil_walkups.py (builds anvil_v68.json from ANVIL's c6 file; endtrim 0.3 default), capgap.py, alongcmp.py, near_local.py, edges.py, grun.sh |

The stub game itself is ANVIL's (EDGECAPS_V68_ANVIL/cloud_tests/stub_game); its README lists the files to copy in. For ANVIL_b, copy this package's anvil_v68.json and probe_anvil68.gd.
