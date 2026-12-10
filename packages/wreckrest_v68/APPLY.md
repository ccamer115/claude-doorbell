# WRECKREST_V68 (wreckrest_v68): a crashed aircraft hull rests on the ground, where it was parked

Switch `wreckrest_v68` (data/v68/wreckrest.json, env `REACH_WRECKREST_V68=on|off`). **OFF in the package. Off = V68 exactly** (three hooks return at once).

## Cause (found 10 Dec 2026 from the PC Leech look: "a downed Leech never falls")
The Leech does not stay in the air after the hit; it was never on the ground. Two faults in the V66 crash path for a craft disabled while PARKED:
1. **It rests on parking pads.** Every craft's collision has four flat pads (0 to 0.4 m boxes) it parks on. The Leech's real hull starts 4.0 m above them (its lift platform is the only thing on the sand), the Hornet's 2.4 m. The crashed hull is made at the parked pose and its lift platform is not drawn, so the wreck hangs: Leech keel 4.0 m over the sand, Hornet 2.4 m, Dragonfly 0.9 to 1.5 m. Craft that park on their belly or wheels (Drawbridge, Bombard, Trebuchet, Sabre...) are fine.
2. **It slides.** `deadstick.gd tick` gives the disabled craft glide speed at once (29 to 96 m/s) and the touchdown is judged a tick or more later, so the parked craft, and then the hull it turns into (`_to_wreck` keeps `c.velocity`), slides 50 to 250 m before it stops. All 11 craft on the desert map do this (cloud probe: Drawbridge 190 m, Sabre 246 m, Leech 51 to 89 m). Costa 27 Nov: "They'll just blow up and turn into crash holes" = where it stands.

## What the switch does
- `hold` (deadstick.gd, 1 hook) + `stand` (mgr.gd on_touchdown, grounded branch, 1 hook): a craft disabled while parked gets no glide speed; it blows up and its hull stays where it stood.
- `tick` (mgr.gd _tick_wrecks, 1 hook): once a hull is at rest (after a roll, a fall or a baked clip too), if its lowest drawn part AND its lowest real hull collision (pads left out) are both over the ground, it sinks by the smaller gap plus 0.35 m dig-in at 7 m/s. Desert maps only. Leech 4.4 m, Hornet 2.8 m, Dragonfly 1.3 m, Drawbridge 0.
- Not changed: craft shot down in flight (their own speed, roll and baked clips), ground vehicles, the parked pose of a healthy craft.

## Apply
`python tools/patch_wreckrest_v68.py SOURCE_ROOT` (`--check` first). Safe to run twice. Needs vehsmoke_v68 v7.3 or later if the aircraft smoke is on (its hull snap waits a quarter second for a new hull to exist in the physics space; before that fix the fire points of a hull that burns from its first tick were not snapped).

## Tests
Cloud 10 Dec (cloud_results/): WR_off PASS (the two faults show: Leech hull slid 88.8 m, hangs 4.03 m), WR_on PASS (all four hulls 0.0 m from the parked spot, lowest drawn part 0.03 to 0.35 m into the sand, Drawbridge did not sink), reds slide and nodrop FAIL as wanted. VSM_on with wreckrest on PASS (fire points on the hull). No script errors.

## PC rows owed (PC_ROWS.bat)
The 4 rows, the all-craft row, VSM_on with the switch on, then a look at a downed Leech and Hornet, and a timing set with several hulls made in one tick (the rest check walks each hull's meshes and collision points once: Leech 1171 points).

## Known limits
- The hull sinks straight down; it does not heel over. A 42 m tall Leech still stands upright on its keel.
- Non-desert maps are left alone (ship decks: no terrain height).
- Tuning: data/v68/wreckrest.json values (dig_m, drop_mps, min/max gap, stand_still).
