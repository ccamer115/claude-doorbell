# Q22 Spirit of Fire hook audit on main 3b73c817 (Claude2 cloud, 14 Dec, finished 13:22Z per date -u). PROPOSE ONLY: nothing changed. Fiction: a video game.
Method: every file / folder named *spirit*, every data flag and REACH_ env name with spirit or sof in it, then the game-side readers of each
(grep over .gd outside tests/ and tools/; Q17's reachability list for whether they load). "Spirit" here = the UNSC ship Spirit of Fire, not the
Amalgam Spirit dropship (data/hulls/cov_spirit_dropship.json, craft id spirit in bfflight hover_aircraft: a different thing, left out).

## Switches (8)
| switch | data default | env | game readers | what it does | demo (desert) uses it? | flag |
|---|---|---|---|---|---|---|
| desert_nospirit_v70 | ON (data/v70/desert_nospirit.json) | REACH_DESERT_NOSPIRIT_V70 | 5 (nospirit, demo, combat, hangar_cover, desert_game_node) | desert: the ship is not built (stand-ins), -110 MB | YES (this is the one that removes the ship from the demo) | KEEP. New 14 Dec; PC rows owed (G200 frame, golden, cold load). Fold after the demo. |
| sof_r7_v61 | ON (data/v61/r7/r7.json) | (data only) | 27 files (r7 layout, ship builder, combat, demo, exterior, rifle...) | the R7 ship layout and its grid/rooms | only through ship_builder, which nospirit replaces on the desert | KEEP: the space game / hangar still build the R7 ship. OFF arm = the pre-R7 ship: STALE (OFF since 1 Dec+). Fold candidate (OFF branch) after the demo. |
| sof_canon_m02 | ON (data/merge02/merge02.json) | (data only) | 3 (sim/merge02 sof_canon, wave, hull loader) | the canon Spirit hull numbers in the merged sim | no (operational sim) | OFF arm STALE. Fold candidate. |
| mapspirit_v59 | ON (data/v59/mapa.json) | REACH_MAPSPIRIT_V59 | 9 (cfg, nav, hangar_v572, mapspirit_v58, exterior, keep, demo, mapa/onebuilder loaders) | the V59 one-builder hangar map | hangar/ship only; desert builds no ship | OFF arm STALE (35 env mentions, all tests/tools). Fold candidate. |
| mapspirit_layout_v58 | ON (onebuilder spirit_hangar(_v59).json layout_flags) | REACH_MAPSPIRIT_LAYOUT_V58 | 5 (cfg, director, hangar_cover, hangar_v572, objective_v58) | V58 hangar layout (stands, cover) | hangar only | OFF arm STALE; superseded by mapspirit_v59's builder (same data file carries it). Fold with mapspirit_v59. |
| mapspirit_sym_v58 | ON (same layout_flags) | REACH_MAPSPIRIT_SYM_V58 | 4 (hangar_v572, objective_v58, mapspirit_v58, presentation) | mirrored (symmetric) hangar bays | hangar only | as above. |
| mapspirit_twins_v58 | ON (same layout_flags) | REACH_MAPSPIRIT_TWINS_V58 (+ REACH_MAPSPIRIT_TWINS_ONLY, a debug arm in mapspirit_v58.gd) | 1 (hangar_v572) | twin vehicle stands | hangar only | as above; TWINS_ONLY = debug arm, retire with it. |
| squad_spirit_v58 | OFF (no flag row; data/v58/squad.json note: "OFF by default ... the Tests row 'Squad: Follow and Guard' turns it on") | REACH_SQUAD_SPIRIT_V58 | 2 (squad_v58, feelb1/squaddrop) | four Marines beside the player in the hangar | no | STALE-ish: only the Tests page and 16 test/tool scripts turn it on. Keep while the Tests row exists; else retire. |

## Files / folders named spirit (not switches)
- fps/v70/nospirit/ (5 files: nospirit.gd + 4 stand-ins): LIVE on the desert. NOTE: Q17's scan lists the 4 stand-ins as unreferenced: false positive (built-path load).
- fps/v58/mapspirit_v58.gd: LIVE (hangar). tests/v58 test_mapspirit*, mapspirit_round, tests/merge01/probe_spirit_axes, tests/kspawn_step0/spirit_probe, tests/v70nospirit/ri_nospirit: gauges.
- data: hulls/spirit_of_fire.json (LIVE: hull), v58/mapspirit.json, v70/desert_nospirit.json, scenarios/v51_duel_c_spirit.json (old space duel; still listed in data/ui/tests_menu_v52/v55.json and tests/v51/test_duels.gd: LIVE on the Tests page), maps/"Claude_s draft - Spirit of Fire.json" (a draft map: no game reader found by name: STALE candidate).
- assets: hulls/spirit_of_fire, interior_library/UNSC/spirit_of_fire_R1..R12 + BRIDGE (13 interior rounds, 20-36 KB each in the tracked tree (the art itself is not tracked): R1-R6 and R8-R12 look like review rounds: tidy-up candidates, no size win in git), deaths/pieces + deaths_x22/seams spirit_of_fire (ship death pieces), merge02/spirit_r10.

## Proposed (Costa's OK needed for anything that removes code; nothing done)
1. Keep desert_nospirit_v70 ON for the demo (it is the only Spirit switch the demo path runs).
2. After the demo: fold the OFF arms of sof_r7_v61, sof_canon_m02, mapspirit_v59 + the three mapspirit_*_v58 layout flags (all ON in data, OFF arms only reached by tests): goes into the Q16 / CRV04 D3 fold table.
3. Retire REACH_MAPSPIRIT_TWINS_ONLY (debug arm) and the draft map json if nobody claims them.
4. Tidy: the 11 non-live interior_library spirit_of_fire rounds (small json folders; no size win), Costa's OK.

## Checks
- Counts read from the tree (grep), not guessed. Limits: a flag read through a generic loader by a built name (REACH_<FLAG upper>) is found by the flag name only; a reader that builds "mapspirit_" + x would be missed.
- No red control: this is a listing, not a check (no new gauge).
