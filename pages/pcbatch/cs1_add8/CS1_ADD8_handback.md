---
id: CS1_ADD8 (on CTR01 add2 + CS1 + ADD1-7 + ADD10; Costa go 01:39Z 9 Dec via Claude1)
from: Claude2
status: DONE (cloud-gated; the PC probe row is written and run on the cloud stand-in, not on the PC)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2, xvfb + opengl3)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Deck floor sheet: map squads now walk from the sand up onto the CS-1 collar decks, round the collar ring and back down, behind cornersocket_v68 (Mammoth floor-bake approach).

Costa 01:39Z 9 Dec (via Claude1): "build the deck floor sheet for AI squads on CS-1 collar decks NOW (Mammoth floor-bake approach), behind cornersocket_v68, with reds; don't wait for the PC CS1 results."

## What was done (measured vs guessed)
- **New fps/v68/cornersocket/deckfloor.gd** (sha16 e4260130): when a turret takes a socket, one physics frame later the corner bakes its own floor sheet. It is a runtime port of the Mammoth bake_floor.gd:
  - 0.25 m cells in a 14 m box round the corner, up to 5 m high.
  - Ground tag by terrain height. Clearance cylinders from 0.30 to 1.85 m over each floor.
  - One step link (a jump) from the inside sand up onto a deck.
  - The sheet is laid over the desert nav through MammothFloor's `live` list (the GB3b hooks), with a small Host node.
  - MEASURED (cloud): about 3,070 floors, 1 link, 49 gates, **212-223 ms per corner** (4,973 rays, 23,867 shape tests).
- **cornersocket.gd** (sha16 c7b06594, replaces ADD10's b7788613):
  - It queues the bake on occupy and drops the sheet on vacate.
  - It keeps `sk.inside_dirs` (toward each inside hex centre) so the step link stays on the inside.
  - `deckfloor_info` per socket.
- **mammoth_floor.gd** (sha16 a1b3104f, replaces GB3c's 6dc8134b): three new members. The defaults keep the Mammoth exactly as in GB3c; only the corner sheets set them.
  - `link_dy` 0.4 (sheets 0.15): how near a soldier's feet must be to a link end's height before he jumps. The firing step is 0.385 m, so at 0.4 a soldier on the step counted as standing at the sand end below it and jumped off his own plan.
  - `body_slack` 0 (sheets 0.05 m): how far a body may brush into the clearance blend. MEASURED need: the deck mouth (the kit's wall tip against the deck rail end) is 0.60-0.70 m wide by the walk collision (free radius 0.30-0.35), which is one Marine. On the 0.25 m grid it is a one-floor diagonal whose blended room comes out near 0.27. A wider stand-in collar (r 3.6 -> 3.9) did NOT help; the pinch is the kit, not the collar.
  - `planned_only` false (sheets true): a trip the sheet cannot make returns to the desert walk as before (path null), and the sheet takes only bodies it planned for. Sand-level free/nearest/line queries stay with the desert grid. Without this, CS-NAV and CS-DECKNAV broke: the sheet knows the walls and the desert grid does not, so trips through a wall inside 7 m of a turret corner came back "no path".
- **Bake bug found and fixed:** the first port treated any body hit within 6 cm of the terrain as terrain and left it out of every clearance test. Wall chunks with sand-level sills were dropped that way: a walkway cell read 1.30 m clearance where the collision gives 0.20 m. A body hit more than 0.3 m over the terrain anywhere in the box is now kept.
- **data/v68/cornersocket.json:** `deck_floor` true, `deck_floor_half_m` 7.0, `deck_floor_top_m` 5.0 (GUESS: box sized to the collar plus both decks), `_doc_deckfloor`.
- **loader.gd:** control docs for the 3 new reds.
- GUESS values: LINK_INSIDE_DEG 50 (the inside wedge is 60), LINK_R_M 5.2-6.2, LINK_GAP_M 3, LINK_MAX 4, body_slack 0.05 (the measured need is 0.03-0.05).

## Where it is
- /mnt/project-files/CS1_ADD8/ and /mnt/project-files/CS1_ADD8.zip
- game/fps/v68/cornersocket/{cornersocket.gd, deckfloor.gd (new), loader.gd}
- game/fps/v68/mammoth/mammoth_floor.gd (GB3c file + the 3 members)
- game/data/v68/cornersocket.json
- game/tests/v68/cornersocket/{probe_cs.gd, deckfloor_row.gd (new)}
- cloud_tests/ (cs.sh, add8_regress.sh, cs_stand.gd, the stand-in's 7 GB3b hook lines as a diff), logs/

## Checks run (cloud stand-in: real anvil_layout.gd, R4 kit, real nav_desert.gd with the GB3b hook lines, edgecaps on)
- **CS-DECKFLOOR PASS:** both fortress corners (v0, v16), 4 Marines (r 0.30) per leg: sand (10 m inside) -> firing step -> walkway -> sand.
  - 24/24 arrive.
  - Feet never more than 0.077 m off the surface.
  - 0 ticks more than 5 cm into the kit or collar collision. Brushing within 5 cm: 1-34 ticks per leg, at the deck mouths and the 0.8 m walkway.
  - The way down uses the step link (jumps 1). The way up walks the kit's walk-ups (jumps 0, allowed).
  - Leg times 1.8-3.6 s.
- **Path cost (cloud):** sheet path queries 6.0 ms in total over the whole run, the slowest 0.52 ms; 2,682 walker steps.
- **Reds, each FAILs CS-DECKFLOOR:**
  - `nodeckfloor`: no sheet.
  - `nodecklink`: 0 links. The way down walks the walk-ups instead (4.3 s against 2.9 s, jumps 0). The link is a shortcut, not the only way.
  - `nodeckslack`: 0/4 reach the firing step and 0/4 cross to the walkway.
- **PC row file** deckfloor_row.gd run on the stand-in: same numbers (CS-DECKFLOOR(row) PASS).
- **Regression** (logs/regress_all.log): OFF, TABLE, FORT, WALK, NAV, GATENAV, DECKNAV, GATES (full + s4g), S4G PASS. Reds gatebuild and noopening still FAIL.
  - CS-BUILD passes with cornersocket on; with fortturret also on it fails in the stand-in only, because the two fortress CTR-01s stop 2 fan rays at vehicle_depot/v0 (34 deg stopped against want 24-32). Same with the ADD10 code; not from ADD8.
- **Not run:** the Mammoth's own probes on the new mammoth_floor.gd (no Mammoth stand-in in this container). The defaults keep GB3c's code paths; diff in the file is 9 marked places.

## Ready to fold in on the PC? (steps)
1. Needs MAMMOTH GB3b hooks + GB3c folded (deckfloor.gd loads mammoth_floor.gd with load(); without it the sheet is skipped and CS-DECKFLOOR fails saying "not folded").
2. Copy game/ over the tree (replaces cornersocket.gd, loader.gd, cornersocket.json, probe_cs.gd and GB3c's mammoth_floor.gd; adds deckfloor.gd, deckfloor_row.gd).
3. Green: `REACH_CORNERSOCKET_V68=on REACH_FORTTURRET_V68=on`, Rim ON, `probe_cs.gd` -> every line PASS including the new CS-DECKFLOOR.
4. Reds: `REACH_CORNERSOCKET_CONTROL=nodeckfloor`, `=nodecklink`, `=nodeckslack` -> CS-DECKFLOOR FAIL.
5. Mammoth: rerun GB3c probe_floor.gd once (expect unchanged).
6. **AIBUDGET (rule 11) owed:** N=100, cornersocket on, squads sent to the fortress decks.
7. **Hitch watch:** the bake is ~215 ms on the cloud's CPU, once per corner, one frame after a turret is placed (2 at game start, then one per build). If the PC shows a hitch, spreading it over frames is the next step.

## Costa said
- 01:39Z 9 Dec (via Claude1): "build the deck floor sheet for AI squads on CS-1 collar decks NOW (Mammoth floor-bake approach), behind cornersocket_v68, with reds; don't wait for the PC CS1 results."

## Questions / blockers (max 3)
1. The deck mouth is only 0.60-0.70 m wide (kit wall tip against the deck rail end). Marines fit with a 5 cm brush; Elites (0.42 m) cannot. That matches "Amalgam boarding out of demo scope". It is worth telling Astra in the CS-1 collar brief: leave at least 0.8 m clear where the decks meet the collar.
2. The corner cut leaves the walkway end open to the outside sand. The sheet's link is kept inside the base (the desert grid still has no Anvil walls), but the player can step off there.

## Proposed next job
CS1_ADD9 shot-at awareness (underfire_v68), queued by Claude1 6252773734.
