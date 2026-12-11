# DBSLIDE_V68: Drawbridge landing lag + slide jitter (dbslide_v68, 10 Dec 2026)
Fiction: a video game. Thread "Fix Drawbridge landing lag and slide jitter". Switch `dbslide_v68` (data/v68/dbslide.json, default OFF; env `REACH_DBSLIDE_V68=on|off` wins).

## What Costa saw (V68_2, 10 Dec)
Landing the Drawbridge at the crash site in HOVER, legs out, a little forward speed, sliding along the ground: very heavy lag, and the hull "freaking out".

## Causes (cloud probe `tests/v68dbslide/probe_dbslide.gd` on the V68 fold2 tree with the V68_PLAY env)
1. **Phantom stand-in.** In HOVER the craft slides craftproxy's 4-box stand-in (hoverproxy_v66 / bfheliproxy_v66). The boxes are cut from the whole hull's bounding box, so all of them reach down to the feet: the Drawbridge's belly box sits 1.1 m under the real belly and its wing boxes 4.3 m under the real wings. On uneven ground or wreck debris the craft rides on those invisible boxes with its legs in the air (0-2 gear rays touching).
2. **No ground reaction for a piloted hover craft.** heli_tick only treats the craft as "on its gear" with 3 feet down. Riding on 1-2 feet or the phantom boxes, W/S/A/D still pitch and roll the hull into the ground while the slide pushes back: measured 60-90 deg tilts and slides on at 14-25 m/s (OFF arms).
3. **Lag** = the same contact: at the crash site the big boxes keep scraping the height-map tile and the wreck pieces (wing_l, boom_l, fragments, the 29,216-triangle walk shell). OFF: ~700 slides over 8 ms in one run vs ~11 on plain dunes; ground ticks up to 2.2x the in-air tick (cloud, indicative).

## Fix (switch on)
- HOVER near the ground uses a second stand-in built from the real hull pieces: the same 4 regions, each box's bottom/top from the real pieces inside it (Drawbridge belly 0.89 m, wings 3.86 m), plus one box per foot from the foot pieces. FLIGHT keeps the old stand-in (crash detection untouched; gauge DB-FLIGHT).
- Ground settle in heli_tick: with collective not lifting and a foot within 0.12 m of the ground, the hull pivots about its lowest foot onto the plane under its feet (60 deg/s, capped 30 deg slope) and counts as on its gear (no stick pitch/roll, slide damped as on flat sand). Resting on something else (hull on debris, normal.y >= 0.7, not rising) also counts as standing, without the pivot. Space gives the stick back at once. Nothing changes in the air.
- Hooks (3 insert-only lines, `tools/patch_dbslide_v68.py <root> [--check|--revert]`): controller.gd `cp66_make()` first line + one const; bfflight/flight.gd heli_tick after `on_gear`. Revert is byte-identical (checked).
- Applies to every hover aircraft by default (`ids: []`); cloud built stand-ins for pelican, falcon, hawk, vulture, lich. Only the Drawbridge was flown in the gauge.

## Cloud results (7 of 7 as wanted), RESULTS_CLOUD_2026-12-10.txt
- ON, dunes (3 spots) and crash site (3 spots): PASS. Settles on 3-4 feet 82-100% of ground ticks, max tilt 0-14 deg, stops within ~10 m, ground tick 0.86-1.39x the in-air tick. DB-FLIGHT PASS.
- OFF dunes / OFF site: FAIL as wanted (6 each). Red `REACH_DBSLIDE_CONTROL=oldshape` (dunes, site) and `nobelly` (site): FAIL as wanted.
- Debris spot (1350,1290): the hull rests on a wreck piece with its feet off the sand, stable (feet check skipped there).

## PC rows owed (timing and the eye stay on INSTALLATION-00)
- P1 `--check`, copy files/, apply on the current V68/V69 tree, import pass.
- P2 the 7 rows in rows_cloud.json with V68_PLAY env (the probe sets its own row env; survival/dropin/flyin OFF in the row). Verdicts must match.
- P3 frame time at the crash site: same probe ON vs OFF, with a V66final/S3 control arm in the same hold (bench drift rule). Want the ON ground windows near the in-air number.
- P4 Costa flies it: `REACH_DBSLIDE_V68=on` in PLAY.bat. Land at the crash site with forward speed, legs out, in HOVER.

## Also seen in the same play log (not this package)
- `slopehug.gd:99` "axis must be normalized" error spammed 11,508 times while Costa drove the Bull (each with a backtrace). Already fixed in BULLTRACK v4 (doorbell 0d6c2a3), not yet in a cut.
- The storm wall arrived at 13:00 run clock, during this landing (12:20-13:36). If the lag was on screen from the storm itself, the physics fix won't cover it.
