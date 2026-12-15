# STALLREVIEW (stallreview_v70, ON) — Costa's STALLTABLE verdicts (15 Dec 2026 01:52Z) folded for v7. Fiction: a video game.
Base: PC HEAD 11273cdc + REVIEW_STACK v6 (cloud tree = 8d973774 zip + diff chain; applies clean alone and together with FLYINALT).
Diff: STALLREVIEW_on_11273cdc_v6.diff (sha in SHA256.txt). PLAY_SAFE: `set "REACH_STALLREVIEW_V70=off"` (PLAY_SAFE_11273cdc_v6_stallreview.bat = v6 bat + that line after STALLPAIR).

## What it sets (data/v70/stallreview.json, one switch)
| craft (id) | top / Shift before | top / Shift now | stall now |
|---|---|---|---|
| Lance (sabre) | 325 / 406 | 260 / 300 | 75 (own) |
| Bombard (longsword) | 300 / 360 | 220 / 250 | 62.2 derived (was 84.9) |
| Moth + space Moth (banshee, space_banshee) | 365 / 420 | 280 / 320 | 44 (own) |
| Dragonfly (seraph) | 300 / none | 260 / 300 | 73.5 derived (was 84.9) |
| Hawkmoth (gigas) | 300 / none | 220 / 250 | 62.2 derived (was 84.9) |
| Drawbridge (pelican) | 203 flown (225 x 0.9) / 283 | 160 flown / 200 | 50 (own) |
| Crossbow (falcon) | 162 / 212 | 120 / 160 | 40 |
| Ballista (hawk) | 180 / 235 | 140 / 180 | 40 |
| Trebuchet (vulture) | 150 / push only | 120 / push only | 40 |
| Lich, Cicada/Amalgam dropship | unchanged (approved) | | |
F1 induced 0.8 for lich, seraph, gigas. F2 Moth: skip 0 + induced 0.8. F3 Lance alt_static_g 0.6 (wins over lancerow_v70's 0.9).

## Choices (Costa can flip)
- **Derived stalls: RE-DERIVED at 28 % of the new top** (Bombard 62.2, Dragonfly 73.5, Hawkmoth 62.2). Why: keeping 84.9 at top 220 leaves the Bombard 2.6 x stall at top and (own wing 3.2) unable to hold level under 92 m/s (modelled); re-derived every fighter sits ~3.5 x stall like the Lance 260/75. Flip: add `"stall_mps": 84.9` to that craft's row.
- **Shift is absolute:** boost_x = Shift / top (Shift top = Costa's number). Dragonfly and Hawkmoth gain a Shift bar (boostEnabled). Trebuchet shift 0 = its HEAVY PUSH stays thrust only (boost.json top_frac 0).
- **Drawbridge:** Costa's 160 is the FLOWN top: a stallreview row sets g19fix airbrake's top share to 1 for that craft (S air brake itself unchanged).

## Hooks (code, all no-ops with the switch off)
bfflight loader.air (tops) · stallflight val() (flight keys), skips() (F2), own_stall_mps (optional row stall) · jetstall stall_mps (same) · g19fix top_x.
Older gauges pinned to their own switch (stallreview override false): tests/v70stallpair/g_stallpair.gd, tests/v70g19fix/test_g19fix.gd arm top, tests/v66bfflight/run_bfflight_tests.gd. tests/v69stallflight arm skip now expects the Moth NOT skipped while stallreview is on.

## Checks (cloud, logs/)
- tests/v70stallreview/run.sh: **STALLREVIEW RUN PASS**. Static gauge ON PASS (every row via the game's own readers); red OFF FAILs 19 rows.
- Drawbridge flown on the game controller (stand-in model), ON vs OFF: top 161 of 160 (OFF 202 of 225); 75 deg climb stalls after 34.6 s (OFF 49.3); 30 deg dive 199 m/s (OFF 250); nostop never parks (lowest 47).
- Gates: swreg GREEN, dupkeys GREEN (keys stallreview_rows / stallreview_flight), flagdoc GREEN, gaugecov PASS, comdrift PASS, playsafe_gate: stallreview_v70 OK (1 pre-existing red on v6: hitfill_v70 has no reader/line, not this diff).
- Model rows (logs/model_rows_v2.json; python port of stallflight, checked vs the 114 m/s figure) refreshed on pages/review/STALLTABLE/.
- Not flown in the cloud: Lance/Bombard/Moth/Dragonfly/Hawkmoth/VTOL rows (the cloud rig has no art and no Moth tuning row; non-dropship rows crash in flight_plane.gd on the stand-in). PC rows below.

## AI and fly-in checks (step 4)
- Survival Dragonfly bombers are scripted runs (fps/v67/survival/bomber_pilot.gd, cfg mps 110): not the air table, unaffected. Wave mix/budget numbers (wavemix/wavebudget, survival_waves.json) do not read flight tops: unaffected. Cicada/Amalgam dropships: AI, stall flight never runs: unaffected.
- Buy-pad air starts (padspawn/hawkfix: max(1.3 x stall, 0.55 x top)): Hawkmoth 121 vs stall 62.2, Dragonfly 143 vs 73.5: above stall.
- Drawbridge fly-in: starts at 160 m/s (now = its top, throttle 1.0), stall 50; FLYINALT entry row PASS (lowest 162 m/s, level after 20 s 172 m/s, no crash). Trebuchet/Crossbow/Ballista are not fly-in craft (flyin craft_actor = pelican).
- Fly-in time: at 160 instead of ~200 m/s the far approach (15.6 km) takes longer; base drop latest 90 s still caps it.

## Mismatch for Costa (NOT changed)
rolltakeoff_v69 computes its own stall as 28 % of the table top with the wreck wing (rolltakeoff.gd:272-283): Lance 92 m/s before (325 top), 73.5 now (260), vs the air's own 75 / wing 1.2. On the page as row RW1.

## PC rows owed (flight feel, Costa or PC lander)
1. One flight-feel row per changed craft (Lance, Bombard, Moth, Dragonfly, Hawkmoth, Drawbridge, Trebuchet, Crossbow, Ballista): takeoff, top speed, a 75 deg climb to stall and recovery, a 30 deg dive.
2. Moth HOVER -> FLIGHT entry with F2 (hover cap 55 > stall 44).
3. Frame time: data only, no new per-frame work; no frame row needed beyond the normal v7 row.
