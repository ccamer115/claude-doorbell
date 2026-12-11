# reqinside_v68: buy terminals INSIDE the Vehicle Depot and the Air Pad

Fiction: Project Reach is a video game. Ask (Costa, 10 Dec 01:00Z): "a terminal inside of the buildings that I can access easily and that spawns the vehicle".

## Cause
V68 already had two requisition terminals (s4gpads_v67, ON in V68_PLAY.bat) plus the U key, but both terminals stand on open ground
OUTSIDE the buildings (Depot one 7 m past its south wall at -83,104; Air Pad one 30 m short of it at 75,-48), so they read as nothing.

## What it does (switch `reqinside_v68`, data `data/v68/reqinside.json`, OFF in data; turn ON in the bats: `set "REACH_REQINSIDE_V68=on"`)
- Vehicle Depot: terminal in the stores room, 4 m straight ahead through the personnel door (south side), facing the door.
- Air Pad: terminal in the flight office beside the buyer's desk, facing the door (south side; at desert floor with s4gairsink on).
- A cyan light over each terminal (no shadow) and a big billboard sign over each door ("VEHICLE / AIRCRAFT REQUISITION - terminal inside").
- Label: "E · buy (delivered on the pads outside) / U · open from anywhere".
- Buying unchanged: nearest free pad of the class beside that building, player seated in the vehicle.
- Needs survival + s4gpads_v67 (both on in V68_PLAY.bat). Red control `REACH_REQINSIDE_CONTROL=outside`.
- **No art, no imports, no .glb/textures.** GDScript + JSON only (re-uses the existing unsc_terminal prop).

## Apply (either way)
A) `python -I tools\patch_reqinside_v68.py <source> --check` then without --check (4 anchored hooks in fps/v67/s4g/s4g.gd + fps/v58/req/req.gd, backs up *.reqinside_v68.bak, keeps CRLF). `--revert` undoes.
B) copy `tree\` over `<source>` ONLY if the two originals match SHAS.txt (fold2 shas).

## Gauge (cloud Linux, V68 fold2 tree + V68_PLAY.bat env, headless) - ALL GREEN 10 Dec ~01:15Z
`godot --headless --fixed-fps 60 --path . -s res://tests/v68reqinside/probe_reqinside.gd` with the PLAY.bat env + `REACH_REQINSIDE_V68=on`
- ON: PASS 6/6 (RI-SWITCH, RI-INSIDE roof 3.9 m / 4.1 m overhead, RI-PATH door->terminal clear, RI-PROMPT E opens the menu, RI-BUY gungoose on D-S2 + banshee on A-1 seated, RI-LOOK). 53 s, 3.4 GB.
- Red `REACH_REQINSIDE_CONTROL=outside`: FAIL (INSIDE, PATH, LOOK) as wanted. Red `REACH_REQINSIDE_V68=off`: FAIL (SWITCH, INSIDE, PATH, LOOK) as wanted;
  the off arm also shows the old outside terminals still work (PROMPT, BUY PASS) = OFF is the old behaviour.
Logs: results_on/, results_reds/. Rows: results_rows.json.

## PC rows owed (logic only, no timing)
1. Apply --check on the V68_1 tree; 2. ON row + 2 reds above (exit 0 / 1 / 1); 3. Costa walks in: Depot personnel door -> terminal -> E.
Perf: 2 small no-shadow omni lights + 2 Label3D; not expected to move the walk gate.
