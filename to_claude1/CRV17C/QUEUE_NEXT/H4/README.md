# H4 (REFILL 18) – one PC flight-feel run for the 9 craft stallreview_v70 changed + the Moth's HOVER -> FLIGHT entry
Claude2 cloud, 15 Dec 2026 ~03:50Z. Base 11273cdc + REVIEW_STACK v6 (+ STALLREVIEW diff for the numbers; FLYINALT diff for row FI). Fiction: a video game.

## Run it (PC, from the tree root)
1. `git apply H4_flightfeel_tests_on_11273cdc_v6.diff` (tests only: `tests/v69stallflight/stallflight.gd`; applies on v6 alone or on v6 + STALLREVIEW).
2. `set GODOT=<Godot_v4.7.2 console exe>` then `CRV17C\QUEUE_NEXT\H4\RUN_FLIGHTFEEL.bat` (all rows, ~25-40 min, headless except DB-REAL).
   One craft: `RUN_FLIGHTFEEL.bat -Only MOTH`. Also `-List`, `-Preflight`, `-NoReds`, `-Craft sabre,banshee`.
3. Exit 0 = no FAIL/TIMEOUT, 1 = a FAIL. Send back `logs_flightfeel\<stamp>\results.json` (one entry per row: verdict, every number, reds, log paths).

## Rows (59: 57 judged, 2 by hand)
| Row | What | Judged by |
|---|---|---|
| G0 | static stallreview gauge | `STALLREVIEW: PASS`; red REACH_STALLREVIEW_V70=off must FAIL |
| <CRAFT>-TOP | 120 s full lever | game's own table line = Costa's top / Shift (±0.5); settled speed 95-103 % of top; red switch off must FAIL |
| <CRAFT>-CLIMB | 75° climb, stall, recover | arm PASS + stall speed ±1 m/s; time to stall and height lost = REF |
| <CRAFT>-DIVE / -NOSTOP / -HANDS | gravity, never parks, no assists | arm PASS + table; dive speed, lowest airspeed, height lost = REF |
| <CRAFT>-SHIFT | Shift from a standstill (not the Moth) | arm PASS (hover craft: kick to 80 % of stall then dive; fixed-wing: no kick) |
| MOTH-ENTRY | Moth boarded still = HOVER, holds 2 s, Z, drops, pulls out | arm PASS; red `--control=noz` must FAIL; times/height = REF |
| DB-REAL | Drawbridge in the real game on real keys (ri_stallflight sf_fly) | windowed, red `--control=off` |
| FI | survival fly-in at 4,105 m AGL, enters flight | start height 4090-4120; red old height + 20 m/s |
| FEEL, MOTH-HAND | Costa's hands, 2 min a craft; Moth HOVER -> FLIGHT by hand | manual |

CRAFT = LANCE (sabre) BOMBARD (longsword) MOTH (banshee) DRAGONFLY (seraph) HAWKMOTH (gigas) DRAWBRIDGE TREBUCHET (vulture) CROSSBOW (falcon) BALLISTA (hawk).

## Expected numbers (cloud, stand-in model, same flight code; REF = printed beside the PC's, "DIFF" past 25 %)
| Craft | top / Shift | stall | climb: stall after / height lost | dive 30° | throttle shut: lowest / came down |
|---|---|---|---|---|---|
| Lance | 260 / 300 | 75 | 37.6 s / 1022 m | 293 | 68 / 850 m |
| Bombard | 220 / 250 | 62.2 | 32.3 s / 949 m | 259 | 44 / 491 m |
| Moth | 280 / 320 | 44 | 44.2 s / 874 m | 309 | 42 / 646 m |
| Dragonfly | 260 / 300 | 73.5 | 37.6 s / 993 m | 293 | 69 / 1085 m |
| Hawkmoth | 220 / 250 | 62.2 | 31.8 s / 940 m | 256 | 59 / 853 m |
| Drawbridge | 160 / 200 | 50 | 34.6 s / 469 m (pilot recovery) | 199 | 47 / 588 m |
| Trebuchet | 120 / 120 push-only | 40 | 25.4 s / 419 m | 158 | 37 / 428 m |
| Crossbow | 120 / 160 | 40 | 25.4 s / 474 m | 158 | 37 / 427 m |
| Ballista | 140 / 180 | 40 | 31.1 s / 444 m | 178 | 37 / 468 m |
Moth entry: flying speed 3.9 s after Z, level 11.6 s after Z, 651 m below the hover height. Fly-in: lowest 162 m/s on the way down.

## What the test diff changes (tests only, no game code)
- `--craft=banshee` now flies: the Moth rows are laid in the way demo.gd lays them (`fps/v59/banshee/loader.gd add_rows`). Before, the arm SKIPPED ("no tuning row").
- New arm `mothentry`. The old standstill arms (nohelp / boost / entry / transition) are Drawbridge arms: on the Moth they FAIL because NOHANDOVER puts a Moth boarded still into HOVER (the game's rule), so the Moth hangs at 0 m/s (logs kept in logs/cloud_arms/banshee_{nohelp,boost,entry,transition}.log). mothentry presses Z the way the game reads it.
- `SF_CLOUD_STUB=1` forces the stand-in model (a tree with .import files but no glb art). Never set on the PC.

## Checks run (cloud)
- 45 arms flown directly (9 craft x climb/dive/nostop/handsoff/boost) + 9 topspeed: all PASS (logs/cloud_arms, trimmed to verdict lines).
- Runner on 15 rows (G0, LANCE-TOP, MOTH-*, TREBUCHET-*, FI): PASS 15, exit 0, every red FAILS as it must (logs/runner/results_15rows.json).
- Runner red control: the whole run with REACH_STALLREVIEW_V70=off -> LANCE-TOP and BALLISTA-CLIMB FAIL on the table numbers, exit 1 (results_red.json).
- Not run in the cloud: DB-REAL (needs real art, windowed), the other 44 rows through the runner (their arms were run directly).

## Notes for Costa (no change made)
- Moth HOVER: Shift + W gave 0 boost ticks (good), but W tilts the nose ~60-67° down and the Moth keeps sinking after W is let go (stand-in, headless). Row MOTH-HAND asks the PC to look.
- Trebuchet Shift top = 120 (push only, Costa's verdict); the table line shows boostMaximum 120.
