# CRV17B item 14 (cheap part): boarding harness for the Coyote family + PC/laptop command list (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: the harness is fixed as far as the cloud can take it. The E-boarding check itself needs the vehicle art (seats come from the model), so it is owed on the laptop or PC. Switch `coyoteboard_v70` (test-side only, in data/v70/crv17b_c2.json, needs CRV17B/00_c2_switches): default ON. Red control `REACH_COYOTEBOARD_V70=off`.**

## What was broken (laptop run 13 Dec + code read)
1. `tests/v58/test_reqvar.gd` knew only the 4 reqvar ids and spawned everything through `fps/v58/reqvar/factory_v58.gd`. **Coyote (warthog_lrv) and Jackrabbit (mongoose_r5)** are made by `fps/v58/req/factory_veh.gd`, and the player names (Antelope, Coywolf, Lobo, Dingo) were not accepted.
2. Its boot `tools/realinput/v58_craft_boot.gd drop_in()` waits for `app.tscn system_view()`. That is null on main after 200 frames (laptop probe), so the F8 hangar drop never happens and every vehicle FAILs at SETUP. That 2D-app-to-hangar path is dead on main. It is not repaired here: the game no longer starts in the galaxy view, and the boarding check does not need the hangar.
3. The desert walk route is CRV17 item 16 (crv16_desertroute, another thread).

## Fix (`14_coyoteboard_v70.diff`, -p1, after 00_c2_switches; test files only, no game code)
- `tests/v70board/family.gd` (new): name or id -> vehicle id + its factory, from the buy catalogues (req.json, reqvar.json). `spawn()` calls that factory.
- `tests/v58/test_reqvar.gd`: `--veh=` takes any family name or id and spawns through family.gd (both spawn sites). Off = the old reqvar-only path.
- **`tests/v70board/ri_famboard.gd` (new): the boarding gauge on a DESERT boot** (main.tscn, Tests row v66_desert_play_medium, as probe_boardcheck does). For each vehicle it does SPAWN with its own factory, 14 m beside the body. Then for EVERY seat it reads from the model: the body is put on that seat's boarding point (a named fixture: no walk), a REAL E is pressed, and the check is that the body is seated in that vehicle in that role. A real E then gets out.
- `tests/v70board/g_family.gd` (new, headless, no art): the 6 names resolve to the right id and factory, and the factory has the row.

## Checks (cloud)
| Row | Result |
|---|---|
| g_family on | **PASS**: Coyote->warthog_lrv (factory_veh), Jackrabbit->mongoose_r5 (factory_veh), Antelope->gungoose, Coywolf->warthog_gauss, Lobo->warthog_rocket, Dingo->warthog_troop (reqvar), all rows present |
| g_family RED off | **FAIL (6)** as wanted |
| ri_famboard Coyote (cloud, no art) | SPAWN ok via factory_veh, then "no seat read from the model" -> FAIL (art) |
| ri_famboard Antelope (cloud, no art) | SPAWN BAD "the model lacks the seat nodes the row names" (art) |
Parse 0 errors on all 4 files. The desert boot, unpause, drop-in skip and both factory paths run in the cloud; only the seats need art.

## Exact commands for the laptop / PC (tree = main 8d973774 + CRV17 stack + CRV17B/00_c2_switches + this diff; the art present)
Run in the source folder (`--fixed-fps 60` keeps timing stable; headless works, windowed is fine too):
```
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/g_family.gd                                   (expect FAMILY: PASS)
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=all                    (expect FAMBOARD: PASS (0))
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Coyote
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Jackrabbit
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Antelope
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Coywolf
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Lobo
godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Dingo
RED: godot --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=Coyote --control=no_e   (expect FAIL: every BOARD-<role> BAD)
RED: set REACH_COYOTEBOARD_V70=off, then ri_famboard --veh=Coyote                                                   (expect SPAWN BAD: unknown vehicle)
```
Paste the `FAMBOARD ...` lines. The old hangar harness, if still wanted (it stops at SETUP until drop_in is fixed): `godot --headless --fixed-fps 60 --path . --script res://tests/v58/test_reqvar.gd -- --scenario=merge02_reach --arm=player --veh=<Coyote|Jackrabbit|Antelope|Coywolf|Lobo|Dingo>`.
