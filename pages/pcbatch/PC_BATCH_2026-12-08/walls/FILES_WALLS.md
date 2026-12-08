# FILES: EDGECAPS_V68 WALLS

Fiction: a video game. Hashes of every file: SHA256.txt (READY.txt is written last). Nothing here goes into the game.

| path | what |
|---|---|
| NOTES_EDGECAPS_WALLS.md | the finding (no caps needed for the raised pose; the earlier locks were the test ground), the table, what is not checked |
| CHECKS.txt | every cloud check with its log, the red |
| LAPTOP_WALLS_DUMP2.md | the laptop's next dump: 4 short headless runs, what to send back |
| EDGECAPS_V68_WALLS_edgecaps-v68-walls.handback.md | the hand-back |
| laptop/tests/v68/edgecaps/model_dump.gd | v2 of the laptop's dump script (LF): --ground=tiles, --pose=raised/mid/lowered, prints ground sha and heights |
| laptop/model_dump_v1_to_v2.diff | the change against the laptop's 8 Dec 03:06Z copy |
| cloud/logs/ | every run named in CHECKS.txt (app_walls_* and why_lab_* are VOID lab runs on the missing ground) |
| cloud/results/ | sweep (wsw_*, sw_full_off) and lock walk (wlw_*, lw_full_off) outputs per ground |
| cloud/inputs/dump_walls_full.json | the laptop dump + the old stand-in plate (solid from below) as used on 8 Dec |
| cloud/inputs/edges_walls_full.json | its sharp edges (tools/edges.py) |
| cloud_tests/tools/walls_labs.py | rebuilds all 11 lab worlds from the dump (flip, backface, h102, hall, hall30, repl, gflip, hm, hm_repl, hm2, box) |
| cloud_tests/tools/add_ground.py | FIXED: the stand-in plate now solid from above |
| cloud_tests/tools/edges.py, grun.sh | edge finder; the run wrapper (runs from gb_game: give full paths) |
| cloud_tests/tests/v68/edgecaps/*.gd | edge_world, edge_sweep, lockwalk, whyblock (stops on a bad path), dbgwall, winding (new), edge_dump |
