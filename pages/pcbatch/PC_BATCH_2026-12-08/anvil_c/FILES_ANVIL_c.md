# FILES: EDGECAPS_V68 ANVIL_c

Fiction: a video game. Hashes of every file: SHA256.txt (READY.txt is written last).

## For the PC
| path | what |
|---|---|
| APPLY_EDGECAPS_ANVIL_c.md | fold steps (3 files if ANVIL or ANVIL_b is folded; else the 4 tree files + the hook), the layout json sha to check |
| ROWS_ANVIL_c.md | rows 28-30 (replace ANVIL_b's rows 25-27), expected lines, the red, timeout 1500 s |
| NOTES_EDGECAPS_ANVIL_c.md | the corner walk-ups, the outer rail end posts and why, which walkways are reached (4 are not, options), crew treads, measured vs guessed |
| CHECKS.txt | every cloud check with its log |
| EDGECAPS_V68_ANVIL_c_edgecaps-v68-anvil-c.handback.md | the hand-back |
| tree/data/v68/edgecaps/anvil_v68.json | REPLACED: 42 caps (532 shapes), `railend_probes` (7, probe only); stamp = art json + layout json |
| tree/fps/v68/edgecaps/edgecaps.gd | REPLACED (CRLF): the loader reads `"only"` (diff: patches/edgecaps_b_to_c.diff) |
| tree/tests/v68/edgecaps/probe_anvil68.gd | REPLACED (CRLF): CAPS counts `"only"`, + CORNER check, watchdog 1500 s (diff: patches/probe_anvil68_b_to_c.diff) |
| tree/tools/patch_anvil_edgecaps68.py | the hook patcher, identical to ANVIL and ANVIL_b |
| patches/ | the two diffs vs ANVIL_b (LF view) |
| bat/ | 00a preflight, rows 28-30, 99a run-all (CRLF), preflight.ps1, run_row.ps1 (the 95d runner, logs in anvil_c\logs) |

## Cloud evidence (not for the tree)
| path | what |
|---|---|
| cloud/cw_*.log, cwall_*.log, cw24_off_dbg.log | corner walks: c2 = ANVIL_c (box, merged), c1 = without the outer posts (red), off, bfred = ANVIL_b's caps (red); cwall = every end (all=1) |
| cloud/why_f24.log | what the locked graze pose touches (walkway deck, RAIL_3's end, titanium web) |
| cloud/dw_c2*.log, dw_c1.log | deckwalk (firing-step walk-ups UP/DOWN/ALONG), box and merged; dw_c2d / dw_c1 with per-run lines (alongdbg) |
| cloud/why_along_*.log, why_pinch*.log | fresh-body probes at the 2 ALONG stops and the 2 ground pinch spots (they walk away) |
| cloud/capgap_c2.log | gap check (0) |
| cloud/app_c2*_off.log | walk-in on the caps-off poses (59 box, 35 merged) |
| cloud/sw_c2*.log, lw_c2*.log, app_c2*_pf2.log | caps-on sweep, lockwalk confirm and walk-in, box and merged; edges_c2.log |
| cloud/climb_c2*.log | stair climb, box and merged |
| cloud/reach_c3.log, corners_c1.log, railends_c3.log | walkway reach (62 of 66) and the two build steps |
| cloud/anvc68_stub_*.log | the PC probe on the cloud stub game: on, merged, off (red), red_only25 (bad place index), red_layoutsha (changed layout json) |
| cloud/dump_c2*.log | the collision dumps (8,066 art shapes + 532 caps; merged 48 chunks) |
| cloud/fs24_minusx_c.png | top view of firing step 24's -x corner: the corner walk-up (red outline) and the outer rail end post (red circle) |
| cloud/ends3.png | the 3 firing-step ends with no walkway landing at the corner (7 +x and 15 -x: gates; 17 -x: outward corner) |
| cloud/caps_variants/anvil_v68_c1_no_outer_posts.json | the red caps file: corner walk-ups without the outer rail end posts |
| cloud_tests/*.gd | cornerwalk.gd (new), deckwalk.gd, whyblock.gd, anvil_world.gd, anvil_dump.gd, anvil_climb.gd, edge_sweep.gd, lockwalk.gd, ptick.gd, ptbody.gd |
| cloud_tests/tools/ | anvil_corners.py (new: the corner walk-ups + "only" lists), anvil_railends.py (new: the outer posts), anvil_reach.py (new), anvil_walkups.py, capgap.py, alongcmp.py, near_local.py, edges.py, topview.py, grun.sh |

The stub game itself is ANVIL's (EDGECAPS_V68_ANVIL/cloud_tests/stub_game); its README lists the files to copy in. For ANVIL_c, copy this package's anvil_v68.json, edgecaps.gd and probe_anvil68.gd.
