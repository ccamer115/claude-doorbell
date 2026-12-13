# buy_02 (buy-menu lane, 13 Dec 2026 ~16:00Z): the grey Bastion in the U menu, for TONIGHT's 5 pm cut. Fiction: a video game.
Costa 15:00Z: "Yeah, let's definitely get it in by tonight" (the Mammoth greybox, Claude 2's GB3c, LOCKED Bastion flight-pad form). Runs ON TOP of buy_01 on lane/buy (do buy_01 steps 1-2 first).
NO Godot during Costa's play windows 10:30-11:00, 2:45-3:15, 6:00-6:40 pm ET. Watchdog 900 s on every run (HUNG past it).

## What it is
- Only the Mammoth part of Claude 2's FOLD1209_PCb (no rifles G5, no squad hooks, no deswalk/nav_desert edits): 6 asset files (assets/v68/mammoth_greybox/, has .gdignore: the script reads the GLBs with GLTFDocument at run time), fps/v68/mammoth/mammoth_greybox.gd + mammoth_floor.gd, data/v68/mammoth_greybox.json (switch mammoth_greybox_v68 now TRUE), tests/v68/mammoth/*.
- New: fps/v70/buy/factory_mammoth.gd (the card's factory) and fps/v70/buy/walkin.gd (walk-in door: price, one at a time, a free pad, the buyer set down by the side step, nobody seated, LAN seats refused).
- Changed: fps/v58/req/req.gd (+2 lines in request(), after the uplink line) and data/v58/req.json (buy_01's version + the `bastion` card: pad_class air_xl = the Air Pad's 110 x 80 m pad A-X1; the hull is 86 x 39 m; price 8000).
- PLAY_SAFE at the cut: REACH_MAMMOTH_GREYBOX_V68=off (hides the card; nothing of the Mammoth loads).

## 1. Apply
GUARD: fps/v58/req/req.gd must be 1b77e69ef070d78e4420963cee7d21e72581a8753c27c23e1f7891390d106cb5 and data/v58/req.json must be buy_01's (52443e728d17a71cc9960476bb0402c1d56cbdc21d43ae2ab4f3601acce4e375). Every other file in buy_02_files is NEW: stop if any already exists. Otherwise STOP and write the RESULT with the shas.
Copy plans\aaa\requests\buy_02_files\* over the tree (shas after: buy_02_sha256.txt). Import once. Commit on lane/buy. `--check-only` on req.gd, fps/v70/buy/*.gd, fps/v68/mammoth/*.gd: no errors.

## 2. LOGIC
a. Claude 2's own greybox gates, headless, REACH_MAMMOTH_GREYBOX_V68=on: tests/v68/mammoth/probe_gb3c.gd, probe_floor.gd, probe_walk.gd (commands as in OneDrive Claude2\deliverables\FOLD1209_PCb\APPLY.md). PASS each. Red: probe_gb3c with the rail posts off must FAIL (as on the laptop).
b. The buy_01 S4GPADS probe (G16 PLAY env) now also buys `bastion`: want `S4GPADS buy bastion: ok true pad A-X1 (air_xl) charged 8000 of 8000`, S4G-BUY green, SCRIPT ERROR 0. Red: REACH_MAMMOTH_GREYBOX_V68=off -> bastion not listed.
c. Golden `check --jobs 2`: the Mammoth only exists once bought, so it must not move (any move: list it, do not re-record).

## 3. EXPORT CHECK (the one real risk)
The greybox folder has a .gdignore and is read as raw files. After the next cut, run the cut exe (PLAY env) with a one-row smoke: buy the Bastion. If it says "could not be made" or logs a missing Mammoth_GB.glb, add `assets/v68/mammoth_greybox/*` to the export include filter in export_presets.cfg and re-export. Report which happened.

## 4. LOOK (windowed, outside play windows)
Picture: include `bastion` in buy_01 step 4 (req_pictures.gd renders every row; with the switch on it is in the catalogue). Plus 3 stills to buy_01_out\bastion\: the Bastion on pad A-X1 from the Air Pad terminal, standing on its side step, on its top deck.

## 5. TIMING (quiet PC only; Costa asked for it tonight, so try hard to find a slot; else CONTENDED and say so)
BASTION-FRAME: desert survival G16 PLAY env, Bastion bought, player on the flight deck 30 s and inside the bay 30 s, vs the same spots with no Bastion. Median + p95 + draw calls. Bar: p95 no worse by 0.5 ms. Rule 8: it ships ON only if this is green; if red or not run, land it with mammoth_greybox_v68 FALSE in data and say so.

## 6. Landing
Land together with buy_01 for the 5 pm cut if 1, 2a, 2b, 2c are green (tag lane-buy-2). Write buy_02_RESULT.md.
