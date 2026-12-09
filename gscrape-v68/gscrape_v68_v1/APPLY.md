# gscrape_v68 v1: ground-scrape bands for aircraft (package for Claude 1)

Fiction: Project Reach is a video game. Ruling (Costa, 4 Dec 2026, V68): a craft that touches the ground is sorted into four bands by sink speed
and slide speed: light kiss, harder scrape, strike, hard hit.
Built 9 Dec 2026 by a cloud thread. Hook anchors were read from `Experiments\x_v68fold2_2026-12-07\source` (PC, 9 Dec ~11:50Z).
**Run in the cloud against the V66 source snapshot (ProjectReach-Source main, 4a44dd4) with the game's own craft controller on Godot 4.5.1,
with a stand-in model (that tree has no art). Not run in the V68 tree, not run in the game, not flown by a person.**

## What it does (switch `gscrape_v68`, data `data/v68/gscrape.json`, default OFF; env `REACH_GSCRAPE_V68=on|off` wins)
Applies to a piloted craft in fast flight (`tick_plane`, `flight_state == "flight"`) that meets ground (contact normal y >= 0.6) while sliding
at 12 m/s or more. Today any touch over 3 m/s puts the craft in CRAWL (`controller.v58_crash_tick`). With the switch on that rule no longer
fires for these touches. Walls, slow bumps, HOVER mode, takeoff and landing keep the old rules.

Score = sink + 0.015 x (slide - 60), in m/s. A lean off the ground's angle of 20 / 35 degrees lifts a touch one band; 75 degrees is a hard hit.

| Band | Score | What happens |
|---|---|---|
| KISS | under 4 | Sparks (sand: a spray), 5 % of speed gone, friction 8 m/s2 while down, 1 % hull plus 0.2 % per m/s of sink, 1 %/s while it stays down. |
| SCRAPE | 4 to 10 | 10 % of speed gone, 3 % hull, then 5 %/s (scaled by slide speed, x0.4 to x2), friction 22 m/s2, the nose is pulled down 10 deg/s (the stick beats it), a small hop (1.5 to 4 m/s up, at most every 1.2 s), a growing chance the lowest engine loses 35 % of its health. |
| STRIKE | 10 to 20 | 12 % hull plus 1 % per m/s over 10. It bounces (0.6 x sink, 5 to 14 m/s up) and flies on its own momentum for 2 s while a spin that dies away turns it: wingtip first (bank 30+) = cartwheel, nose first (12+ into the ground) = nose flip, else a flat slam. The stick works throughout. Then the path bends back onto the nose. A wingtip strike costs that side's engine half its health. |
| HARD | 20 and over | The craft is disabled and the existing crash system judges the touchdown there and then: `deadstick.judge` then `mgr.on_touchdown` (belly-in, hard landing or fatal by its own table, freefall limits included). |

Also HARD: within 4 s of a strike, a slow touch leaned past 35 degrees (it ended on its nose or a wingtip).

Fit with the crash rulings (Costa 3 Dec): no band sheds a part, swaps a skin or chars the hull. The craft stays whole while the stick works.
Hull damage goes through `AirDmgV66.damage` (the one hull pool), so a craft scraped down to its disable line goes dead-stick the normal way.
Engine hits go through `EngV66.on_hit` (the normal engine rules, flightdmg_v67 fade included). A survivable touchdown keeps its clean skin
because nothing here touches skins.

Fit with the Crash Lab: the lab's touchdown table (belly-in to 12 m/s sink, hard landing to 25) sets the scale; STRIKE ends at 20 so the
crash system still sees a 20 to 25 m/s "hard landing" window before fatal. The numbers live in their own file for now; the lab does not show
the bands yet (see Gaps).

Red controls: env `REACH_GSCRAPE_CONTROL=flat|nobounce|nohandoff`. Per-craft numbers: `values.craft.<actor id>` in the data file.

## Files
- New: `fps/v68/gscrape/gscrape.gd`, `data/v68/gscrape.json`, `tests/v68gscrape/gscrape.gd`, `tests/v68gscrape/stub_model.tscn`.
- Hooks: 3 anchored one-line edits in `fps/actors/dropship/controller.gd` (the preload, `travel()` after the jetstall line, `contact()` wrapped
  round `closing_v58` in the `v58_crash_tick` call). Both calls return their input while OFF.

## Apply
```
python -I tools\patch_gscrape_v68.py <V68 source dir> --check     # every edit needs an anchor that matches exactly once
python -I tools\patch_gscrape_v68.py <V68 source dir>             # backs up controller.gd as *.gscrape_v68.bak, hooks, copies files\
python -I tools\patch_gscrape_v68.py <V68 source dir> --revert    # put back
```
Checked here: `--check`, apply and `--revert` against the staged copy of the V68 fold tree's controller.gd (revert is byte-identical).

## What ran in the cloud (V66 snapshot, Godot 4.5.1, stand-in model)
`godot --headless --fixed-fps 60 --path . --script res://tests/v68gscrape/gscrape.gd -- --arm=<arm> [--control=<red>]`

| Arm | Result | Red control | Result |
|---|---|---|---|
| rule (table edges, part, spin directions, bounce height) | PASS | widen | FAIL |
| off (switch off: a 5 deg touch still gives CRAWL, module records nothing) | PASS | on | FAIL |
| bands (1.5 / 5 / 12 / 25 deg at 60 m/s: kiss, scrape, strike, hard; hull lost 1.5 % < 3.0 % < 14.5 %; strike bounce 4.8 m) | PASS | flat | FAIL |
| recover (13 deg nose strike: full pull from the touch is flying and climbing at 8 s, hull 85 %) | PASS | nobounce | FAIL |
| handoff (25 deg: craft down, crash system's touchdown recorded) | PASS | nohandoff | FAIL |

Sweep at a 225 m/s top speed, hands off: `SWEEP_CLOUD_2026-12-09.txt`. Short version: at 146 m/s a 1 degree touch is a kiss, 2 degrees a scrape
that chatters into a strike and ends in the crash system within about 5 s, 4 to 6 degrees a strike, 9 and over a hard hit. At 225 m/s 1 degree is
already a scrape and 6 degrees a hard hit. Pulling up at once from a 3 degree scrape at 150 m/s costs 3 % hull and the craft flies away.

Noise in that tree that is not this package: missing desert splat images and `LoadLedger` parse errors from `client/hud/style.gd` (no import cache).

## PC rows (owed, none run yet)
1. `--check` against the current V68 tree, then apply in a test copy.
2. OFF = before: the `off` arm, then the core gate with the switch off.
3. All five arms PASS and all five red controls FAIL on Godot 4.7 with the real Drawbridge model.
4. `--arm=sweep` at the build's own speeds (no `--top`), table saved.
5. In the game on the desert map with `REACH_GSCRAPE_V68=on`: fly the Drawbridge into dunes with real input. Confirm the bands show up in
   `GScrapeV68.log_rows` (the far ground has no collider; contacts come through the craft proxy), sparks and sand spray appear, no CRAWL.
6. A hard hit in the game: the crash system's skid, wreck and clean or burnt skin play as they do for a shot-down craft.
7. Frame time with the switch on and off in a low pass (no physics queries were added; expect no change).
8. With `flyfeel_v65`, `jetstall_v66`, `zkeep2_v67`, `flightdmg_v67` and `freefall_v68` each on: a strike still bounces and recovers.
9. Real-input recover row (the cloud arm calls `request_pitch`, which is what the mouse handler calls, not a real mouse event).

## Gaps
- Every number is a guess until Costa flies it. Kiss is narrow at speed (under about 1 degree at 150 m/s) because sink grows with speed.
- HOVER mode touches are not covered (old rules). NPC-flown craft get the bands only where the controller already runs its crash tick (piloted).
- One set of numbers for every craft; fighters and heavies want their own rows (`values.craft`).
- No sound. Effects reuse the skid's spark, dust and sand stamps.
- Not synced over the network.
- The Crash Lab has no band view yet; the lab and the game would share `data/v68/gscrape.json` once it does.
- The snapshot's Drawbridge has a pitch limit and a full pull is about 8 deg/s after a ramp; the nose flip was sized to that (12 deg total).
  If V68's flight has more authority the flip can be made rougher.
- Hands off at low speed a craft held nose-down can sit at about 12 m/s trading kisses with the old rule.
