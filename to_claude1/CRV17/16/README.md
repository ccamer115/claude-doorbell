# CRV17 item 16: the REQVAR / MONGOOSE / CREWYIELD gauge harness on the desert walk grids
Base: main 8d973774 + CRV17/00_switches (apply that first). Fiction: a video game.

Diagnosis (by code): the three gauges walk the body to each seat with tools/realinput/body.gd. Its route_info() reads nv.grid.get_id_path(...):
fps/merge02/nav.gd has an AStarGrid2D `grid`, the desert walk grids (fps/v66/desert/nav_desert.gd, desnav) have none -> "Invalid access to
property or key 'grid'" and the walk never routes. test_reqvar / test_vehcrew / test_vehdmg _scene() also dump d.nav.solid row by row:
nav_desert has no `solid` and is 6000 x 6000 cells (a 36M-cell loop, then the same error).
Fix, switch crv16_desertroute (data default ON; env REACH_CRV16_DESERTROUTE=off = the old reads):
- body.gd route_info: a nav with no `grid` -> nv.find_path(a, target); ok = a path whose last point is within 6 m (the same 6 m rule). Hangar nav unchanged.
- the 3 tests' _scene(): the hangar map only when d.nav.solid exists and matches w x h; else nav {} (no map under the plotted lines).
OFF-identical on the hangar nav (merge02): the grid branch runs exactly as before.

Gauge: godot --headless --path . --script res://tests/crv17/g16_body_route.gd (stand-in navs with the real shapes; no map needed)
- 8d973774 body.gd, and patched with REACH_CRV16_DESERTROUTE=off: G16 FAIL (SCRIPT ERROR 'grid' on the desert nav)   <- seen red, cloud
- patched: G16 PASS (desert routes: ok, 3 points, end 0 m; hangar answers as before)                             <- cloud
Not run: the three real gauges (they need the real app's art: in the cloud they stop at SETUP "dropped into the hangar" on 8d973774 too).
Run them on the PC with requisition_v65 on (buy_01 step d).
