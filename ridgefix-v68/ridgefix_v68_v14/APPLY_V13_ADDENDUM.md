# RIDGEFIX_V68 v1.3 add-on (10 Dec 2026) - later sections win over APPLY.md
Same switch REACH_RIDGEFIX_V68=on, same apply command (`python -I apply_ridgefix_v68.py "<source>"`, ~6 min now). Replaces v1.2's data folder.
New in v1.3:
1. Gravel on the new roads and the strip: splat0/splat1 repainted (packed on the road, rock/strata redone on every cell whose height changed),
   ground colour re-baked with tools/desert/bake_groundcolor.py (GROUNDCOLOR PASS).
2. Tac-map 2D preview (preview_height.png) now from the new ground.
3. Fighter strip 900 m x 60 m (Costa 10 Dec: wheel landings too), same centre (250,-750), heading 202.5.
4. Road feet: an approach is graded downhill onto the open floor where the road ended against a lip; P2's no longer runs back into a cliff
   bay (it now leaves east at 71 m) and has a 36 m flat turning pad at the bend.
IMPORT: 4 pngs in data/v68/ridgefix/ (splat0_4m, splat1_4m, groundcolor_4096, preview_height) ship with .import stubs (no uid/path; Godot
fills them). RUN THE GODOT IMPORT PASS after apply (about 10 min) or the game silently reads the V68 pngs.
Drive gauge: run with --fixed-fps 60 -- --secs=900 (tanks are slow; gate_rows_cloud.json).
Cloud verdict (results/v13_gates_final): DTERR PASS, DESNAV 0/76 PASS, RFROAD PASS, red FAIL as wanted, GROUND PASS.
Both AI Warthogs reach both road heads every run. AI Scorpions are flaky: P1's reached the top in run A (same P1 road) but stopped half way
(110 m, on the road centre, nothing in the way, its planner ends its path there) in the final run; P2's circles its first waypoint at the foot.
Read as a tank-driver/planner limit, not a blocked road: needs a hands-on drive by Costa or a crew_v58 tank follow-up.
