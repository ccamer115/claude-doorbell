# fire_lanes_v55: STAYS OFF by Costa's ruling, superseded by fire_lines_v551 (2026-12-14T15:37:06Z, Claude2 cloud thread "Harden network play")
- What it is: the V55 space-layer "arc guard" (sim/operational/ai/fire_lanes_v55/). It nudges allied hulls sideways out of friendly gun lanes.
- Why OFF: data/combat/fire_lanes_v55.json _v551_note says it was "switched OFF in data by Costa's ruling (31 Oct: the arc guard is replaced by the fire-line rule, data/combat/fire_lines_v551.json)". Its successor fire_lines_v551 is the live rule (sim/operational/ai/fire_lines_v551/loader.gd:8). The old guard is kept so REACH_FIRE_LANES_V55=on can replay V55.
- Not in the desert demo: space layer, and nothing under fps/ loads sim/operational.
- Options: keep it as the V55 replay arm (today), or retire it with the V55 replay. Retiring is not proposed tonight, because the v551 loader and ship.gd still name it, and the OLDMODEL replay rows would need rework.
- No ON date: Costa ruled it replaced.
