# trip_pace_v51 stays OFF (Claude2, 2026-12-14T15:33Z): Costa's own design call, galaxy map layer (not the Desert Firebase demo)

Reason: data/movement/trip_v50.json records it as SHIPPED OFF under D-V51-MOVEMENT-03 ('Costa's call'). ON makes the galaxy map show ~27-31 min for the demo map's capital-to-Halos trip instead of ~3:28; that is the true watched-fleet time, but it visibly misses Costa's 3-5 minute target (R-T7-5). Flipping it is a game-feel decision (trip length), not a bug fix, so it is not ours to switch on.
Gauge already exists: tests/v51/test_triptime.gd forces it ON (honest trip); --shipped runs the data's OFF.
Deciding: Costa (question: show the real 27-31 min, or retune galaxy speeds to land 3-5 min, then ON). Not on the 26 Dec desert demo path (sim/transitions + sim/strategic only).
