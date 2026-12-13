# CRV17B item 15 (cheap part): boost FX on the Bombard and a real kick on the generic plume (Moth) (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: the logic is done; the look is NOT reviewed (no craft art in the cloud). Switch `boostfx_v70` (needs CRV17B/00_c2_switches): data default ON. The off switch and red control is `REACH_BOOSTFX_V70=off`. The laptop owes a clip from directly behind each boost craft, boost on vs off.**

## Diagnosis (code read)
Every engine FX path gets the craft's `boost_active`: the generic plume (effects.gd), FFX-02 nozzle and propulsion jets, the Lance engines, the Hawk torch and the old Vulture's vulengines. Two gaps:
1. **Bombard (longsword):** its FFX-02 row has `"boost": false` (data/v66/ffx02/ffx02.json), so its propulsion FX never see the boost. It shows no boost FX at all.
2. **Moth (banshee) and every craft on the generic plume:** boost only raised the plume target from 1.0 (top speed) to 1.6, eased at 9/s. A 1.5 s Moth DASH reaches ~1.5x the rest plume, which is weak. (I wrongly said "vfx2 glue" earlier. vfx2 draws the Moth's guns; its engines are effects.gd's generic plume.)

## Fix (`15_boostfx_v70.diff`, -p1; after 00_c2_switches)
- `fps/v70/c2b/boostfx.gd` (new): `row_boost(row)` and `plume(boost, old_target)`.
- `data/v66/ffx02/ffx02.json`: the longsword row gets `"boost_v70": true` (the old `"boost": false` stays, so off = before).
- `fps/v66/ffx02/bind.gd command()`: the boost flag goes through `row_boost`.
- `fps/systems/effects.gd`: while boosting, the plume target is 2.6x the rest plume (longer and wider), eased in at 24/s (full in ~0.1 s) and out at the old 9/s.
- Off: both return the old values, so the code path is identical.

## Gauge `tests/v70boostfx/g_boostfx.gd` (headless, <1 s)
| | BOMBARD (real bind.gd command() + real json row, stand-in craft) | PLUME (effects.gd's lerp, 60 Hz, 0.25 s into a boost) | verdict |
|---|---|---|---|
| on | boost true while burning, false without | 2.60 (rest 1.0) | **PASS** |
| RED off | boost false while burning | 1.54 | **FAIL (2)** as wanted |
Parse 0 errors (effects.gd, bind.gd, boostfx.gd). The PLUME check runs effects.gd's formula through the helper, not effects.gd's frame loop (it needs a game with art).

## Owed on the laptop (art + window), after 18:15Z
An MP4 at 720p, under 14 MB: the Bombard, the Moth and one FFX-02 craft (Drawbridge), each from directly behind, boost on vs off (and `REACH_BOOSTFX_V70=off`). If 2.6x reads too long or short, the number is `BOOST_BURN` in boostfx.gd.

## For the laptop (added 17:20Z): the boost craft and what to film
Boost craft = every row in data/v69/boost.json values.craft (Shift in FLIGHT mode):
| actor id | name | label | FX path that draws it | changed by this patch |
|---|---|---|---|---|
| falcon | Crossbow | BOOST | FFX-02 propulsion (boost true) | no |
| hawk | Ballista | BOOST | FFX-02 propulsion (+ torch) | no |
| sabre | Lance | AFTERBURNER | Lance engines set_drive(boost) | no |
| longsword | Bombard | LONG BURN | FFX-02 propulsion, row boost false | **yes: boost_v70 lets it through** |
| pelican | Drawbridge | BOOST | FFX-02 nozzle (boost true) | no |
| vulture | Trebuchet (E2) | HEAVY PUSH | FFX-02 propulsion (boost true) | no |
| banshee | Moth | DASH (1.5 s) | effects.gd generic plume | **yes: 2.6x kick at 24/s** |
Steps per craft (PLAY.bat, desert): take off, get into FLIGHT mode at cruise, then film ~3 s straight and level, hold Shift ~2 s, release. Do this twice: (a) as built, (b) with `REACH_BOOSTFX_V70=off`. Camera from directly behind the craft, plus one side view. Put the a/b clips side by side, 720p MP4, under 14 MB.
Minimum set for the 5 pm question: Bombard and Moth (the two this patch changes) a/b, and the Drawbridge (a) only, as the FFX-02 reference.
Headless gauge on any tree: `godot --headless --path . --script res://tests/v70boostfx/g_boostfx.gd` should give PASS. With `REACH_BOOSTFX_V70=off` it should give FAIL (2).
