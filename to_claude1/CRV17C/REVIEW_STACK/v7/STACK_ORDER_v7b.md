# REVIEW_STACK v7b: stack order (on PC main 11273cdc + v6 + v7a)

v7b diff: REVIEW_STACK_v7b_on_11273cdc_v6_v7a.diff (sha256 fb6a54a3..., 120 files). Combined v6+v7a+v7b on plain 11273cdc:
REVIEW_STACK_v6v7_on_11273cdc.diff (sha256 35c1a255..., 341 files). Bat: PLAY_SAFE_11273cdc_v7.bat (504 set lines; every new switch has its off line).

Clean apply test (15 Dec ~03:40Z): on a plain 11273cdc export, (a) v6 then v7a then v7b, and (b) the combined diff, both apply with rc 0
and give a tree byte-identical to the stack HEAD (diff -rq: 0 differences).

## Files deleted in v7b
- None. v7b only adds and edits files. (v6 and v7a deletes are listed in STACK_ORDER_v6 / STACK_ORDER_v7a, all Costa-OK'd.)

## Order (each item ON in data, PLAY_SAFE off line, gauge PASS ON, red FAIL)
1. stormfeel_v70 (1d1c835b; Costa "Build it", COSTA_CALLS_1215). Gauge GREEN (cloud needs the dropship.glb.import set aside: stub controller).
2. growcap G16 squad_v58 plans cap (b65bd8e7). Red via -- off.
3. nearbudget_v70 (d1e06191 + swreg entry by key). Clears the v7a batdead note on REACH_NEARBUDGET_V70 (reader now present).
4. netcap view_by_shift whole-dict cap (d2dc6b6b). Red via -- red.
5. flightrays_v70 (c76aa5d5). flight_plane.gd hand-merged: FlightRaysV70.apply loop, then StormFeelV70.post_move(c).
6. engoffclear_v70 (a9daa544; Costa 02:04Z engine-off note) + dupkeys values.grace_s meaning row.
7. engoffpause_v70 (035d5558).
8. gearspawn_v70 (01b12b44) + LAN pair gauge (fe36450e): ON rc 0, red rc 1. Gauge's two redundant awaits removed (warnscan).
9. orbitalopen_v70 (ac3fd59a; Costa 02:02Z). swreg red line fixed to tests/v69strike/game.gd:22.
10. stallreview_v70 (583da554; Costa verdicts 01:52Z). stallflight.gd preloads hand-merged with stormfeel.
11. flyinalt (5af991c8, data only).
12. lancewarm_v70 (4d94b832; Costa 02:09Z Lance stutter).
13. Gemini 3 bombroof_v70 (f3541bc2) and Gemini 5 splashstarve_v70 (8229e9ea). Both run.sh GREEN.
14. cockpitaim_v70 (bb601de3; Costa 02:06Z: reticle stuck in the Drawbridge/Trebuchet cockpit). Hover cockpit eye fixed to the hull, camera only.
    Gauge GREEN on pelican + vulture; reds (switch off, CONTROL=level) FAIL.
15. Gemini 8 focusmenu_v70 (10674cb9), Gemini 1 crewseat_v70 (f89146e4), Gemini 2 pilotlost_v70 (969163ea), in that order.
    Gauges 5/5, 10/10, 7/7 GREEN here; reds fail 4/6/5. Six unused-parameter warnings underscored (pilotlost.gd rider_free _game; two test stubs).
    Note for the owner: the three run.sh header comments still say "red (engoffclear off)"; the reds they run are their own. Comment only.

## Not in v7b (open)
- Review MEDs lanpick (bind-all), survceil (Marines-only soft-lock), loadfinish (background preload draws): fixes not delivered yet.
- Gemini items 4, 6, 7, 9, 10: owners still working (see QUEUE_NEXT/CRV05_GEMINI/DEDUP.md).

## PC rows owed (v7a + v7b)
- C20 soldier cap 140 -> 200 timing; C21 wavebudget frame; CRV05-5 brainmiss AIBUDGET.
- vrowsonce frame; riderhitphys hit_table/soldier_trace; wavemix PC_ROW_WAVEMIX frame (before/after).
- drbfan; reach_soldier DLL rebuild (G5 vehicle split + brainscan; no DLL in the diff).
- flightrays flight_tape; lancewarm first-shot timing.
- engoffclear ri_engoff row; engoffpause row; gearspawn LAN pair on PC; orbitalopen with real art.
- stallreview + stormfeel fly rows with real dropship art.
- Gemini 3/5 PC_ROW (bombroof, splashstarve); cockpitaim with real D77/E2 art and live missiles (Costa plays it).
- G8-PC focusmenu Alt-Tab in a LAN game; G1-PC crewseat LAN gunner seat; G2-PC pilotlost door-gunner bail.
- boot_world re-record on the PC (+33 nodes: reasons in GATES_v7b).
