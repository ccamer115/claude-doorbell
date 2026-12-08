# FILES (anvil): per file, its rows, sha256 (first 16) and status. Fiction: a video game.
| file | rows | sha256 | status |
|---|---|---|---|
| fps/v68/edgecaps/edgecaps.gd | 22-24 (and the #95 rows) | 11cf2550c6eb2ca7 | CHANGED vs the #95 package (piece caps + layers; #95 caps behave as before): patches/edgecaps_gd_95d_to_anvil.diff. CRLF. |
| data/v68/edgecaps/anvil_v68.json | 22-24 | 5f4d3b32422de9f5 | NEW: 64 caps, stamped with anvil_collision_art.json (56fbc73d...) |
| tests/v68/edgecaps/probe_anvil68.gd | 22-24 | 53d153552cdded01 | NEW, test only. CRLF. |
| tools/patch_anvil_edgecaps68.py | 00a (--check), fold | 573feb4b91ca48eb | NEW: adds/removes the 5 hook lines in fps/v66/desert/anvil_layout.gd |
| fps/v66/desert/anvil_layout.gd | 22-24 | - | 5 lines by the patcher (not shipped as a file): patches/anvil_layout_edgecaps68.diff |
| data/v68/edgecaps/edgecaps.json | (fold only) | - | unchanged from #95: one switch "edgecaps_v68", false until the rows pass |
