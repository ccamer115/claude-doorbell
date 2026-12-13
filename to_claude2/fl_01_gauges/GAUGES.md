# fl_01 gauges (13 Dec 2026): flight oomph, hover impact, crawl removal. Fiction: a video game.

All three are arms of ONE script: `res://tests/v69stallflight/stallflight.gd` (the game's own dropship controller on a flat slab, stand-in model when the art is missing). The arms only exist after `to_claude1/fl_01/fl_01.patch` is applied (same branch, commit 4123d48).

Run: `godot --headless --fixed-fps 60 --path <tree> --script res://tests/v69stallflight/stallflight.gd -- --arm=<arm> [--craft=falcon --table] [red control]`
- Base env = the build's PLAY.bat `REACH_*` lines. Watchdog 400 s. Send output to a file (thousands of harmless p_offset lines).
- Each run prints `[PASS]/[FAIL] <CHECK> ...` lines and exactly one `STALLFLIGHT-<ARM>[craft]: PASS|FAIL` verdict line. Logic only, no timing.
- Cloud tree trap: move `fps/assets/models/dropship.glb.import` aside when the art is not imported, or the controller's setup() dies and the Drawbridge prints SKIP.
- Craft: default = Drawbridge (gauge id "dropship", actor "pelican"); `--craft=falcon --table` = Crossbow; `--craft=trebuchet`.

| | 1. Flight oomph | 2. Hover impact | 3. Crawl removal |
|---|---|---|---|
| Arm | `--arm=oomph` | `--arm=hithover` | `--arm=hitplane` |
| Measures | FLIGHT mode, nose level, full lever, no stick, no Shift, 12 s, starting at 80 % of the craft's stall speed (where the Shift kick leaves it) | HOVER mode, level, hands off: a 25 m/s belly drop, then a 5 m/s landing; hull share after each | FLIGHT mode, 20 deg nose down at 70 m/s from 25 m up, full lever, 6 s: hull after the hit, CRAWL state, metres moved backward |
| Pass bar | OOMPH-NOSTALL never stalled; OOMPH-SPEED >= 1.5 x stall speed after 12 s; OOMPH-HEIGHT <= 200 m lost | HITHOVER-CONTACT reached the ground; HITHOVER-DAMAGE hull < 90 % after 25 m/s; HITHOVER-SOFT hull 100 % after 5 m/s | HITPLANE-CONTACT hit; HITPLANE-DAMAGE hull < 100 %; HITPLANE-NOCRAWL never crash_state "crawl"; HITPLANE-NOBACK < 0.05 m backward |
| Cloud numbers | Drawbridge 122 m/s, 152 m lost; Crossbow 109, 114; Trebuchet 127, 165 | Drawbridge 75 %, Crossbow 68 %; soft 100 % | Drawbridge 87 %, Crossbow 89 %; never CRAWL; 0.00 m |
| Red control (must FAIL) | `--set=induced=3.2 --set=thrust_static_g=0.6` : Drawbridge stalls after 6.1 s, 85 m/s, 251 m lost | `--control=old` : FAIL HITHOVER-DAMAGE (hull 100 %) | `--control=old` : FAIL HITPLANE-DAMAGE + HITPLANE-NOCRAWL |
| Guards | `data/v69/stallflight.json` craft rows pelican / falcon / hawk / vulture (`induced 0.8`, `thrust_static_g 0.8`) and the `induced` read in `fps/v69/stallflight/stallflight.gd` travel() | `controller.gd v69_hover_hit()` + the closing / gear-sink read in `fps/vehicles/flight_hover.gd _move()`; numbers `data/v58/craft.json hover_impact_*` | `controller.gd v58_crash_tick()`: `crawl_on_hit 0`, `stuck_crawl_hover 0`, `damage_from_mps 12`, `soft_share 0.25` in `data/v58/craft.json` |

Unchanged arms that must stay PASS with the patch (they guard the 5 Dec stall ruling against the oomph numbers): `topspeed` (224-225 of 225), `climb` (a 75 deg climb still stalls), `boost` (Shift kick stops at 80 % of stall), `nostop`, `dive`, `handsoff`, `unit`, `off`, `entry`, `flyseq`, `nohelp`; and `topspeed|climb|boost|nostop --craft=falcon --table`.

Known limit: without hull art the rig reproduces the CRAWL (the cause of the back-up) but not the push-out itself, so HITPLANE-NOBACK passes on old code too; on a tree with the real hull it is a live check.
