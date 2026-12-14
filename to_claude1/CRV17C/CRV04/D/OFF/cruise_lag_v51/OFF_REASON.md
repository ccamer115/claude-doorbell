# cruise_lag_v51: STAYS OFF, with a written reason (D-V51-MOVEMENT-04) (2026-12-14T15:18:55Z, Claude2 cloud thread "Harden network play")
- What it is: in the operational (space) fleet movement (sim/operational/movement/cruise/loader.gd:125, x2_fleet_moves.gd:562-591), the fleet lead waits for a member far behind its slot before it climbs.
- Why OFF (data/movement/cruise_x17.json _flag_doc_lag_v51): "SHIPPED OFF (D-V51-MOVEMENT-04: an experiment that helped one fleet and exposed a stall in another; the lead / Costa decide". ON would bring back a known fleet stall.
- Not dead: 3 code reads plus the test_old_model PUTBACK row (force_v50_lag).
- Not in the desert demo: nothing under fps/ loads sim/operational, so it does not change the 26 Dec Desert Firebase demo.
- What would flip it ON: fix the stall it exposed (TRIPTIME fleet row), then data true with PLAY_SAFE REACH_CRUISE_LAG_V51=off and a TRIPTIME red.
- ON date: none before the demo (space layer out of the demo). Costa's call: fix after the demo, or retire with the operational layer.
