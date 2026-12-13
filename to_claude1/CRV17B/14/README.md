# UPDATE 14c (13 Dec ~17:50Z): after the laptop's 8d973774 run, PLEASE RERUN

Apply `14c_famboard_hold_roles_why.diff` on top of 14 + 14b, or copy `ri_famboard.gd` over tests/v70board/ri_famboard.gd. The commands are unchanged. Test file only, no game code.

1. **Exit is NOT a game bug.** Leaving any seat is **hold E for 1.0 s** (`exithold_v66`, Costa playtest #9, data/v66/bfflight.json `hold_s` 1.0). demo.gd `apply_input`: seated, `ExitHoldV66.press()` takes the E and starts the ring, and the exit runs in `ExitHoldV66.tick` once it has been held. The gauge was tapping E for 3 frames, so all 5 taps were rightly ignored and the message stayed "Seat secured". The gauge now holds E for 84 frames (1.4 s).
2. **Role names:** vehicle_v58 seat roles are not the seat ids (seat "passenger" has role "troop_passenger"). The gauge now checks the seat the body sits in by id (`candidate`, or `hog.role` for the rover family), and prints both.
3. **Coyote / Jackrabbit "Seat unavailable; stop / land first":** NOT proven yet (I can't reproduce it without the art). That text comes from possession.enter() when the vehicle is occupied, or when not may_board() and not resting(). For the rover family, may_board -> can_exit() needs speed < 0.6 m/s, tilt under 0.35 rad on both axes, and **every wheel's 1.8 m down-ray to hit ground with normal.y >= 0.7**. Likely cause: the spawn spot (14 m beside the body, on dunes) tilted it or left a wheel over a slope or edge. The gauge now:
   - picks the flattest of 16 spots 14-28 m out,
   - waits until the vehicle has settled (speed < 0.3, up to 300 frames) before the first seat,
   - prints `WHY-<role>` on every refused E: occupied, crew, speed, tilt, wreck, carried, can_exit, at_rest, may_board, resting, and each wheel ray (what it hit and its normal.y).
   If WHY shows a wheel MISS or a normal under 0.7 on flat sand, that is a real boarding bug in the game. Send me the WHY lines.
4. **12,747 freed-instance errors:** these came from the gauge's `v.queue_free()` while the squad rode the vehicle (crew_v58 `_place`, audio, squadmind still held it). The gauge no longer frees vehicles; it leaves them parked, each at its own spot 12 m clear. The game's own lists (crew_v58.gd:255 assigns `r.get("veh")` to a typed var before is_instance_valid) would show the same errors if the game ever freed a ridden vehicle. Not patched: the harness was the only cause seen.

Cloud run after 14c: runs to the end. SPAWN and spot lines print (flat stub ground, spread 0.00). No seats without the art, and no new script errors (the same no-art errors as before).

---

# UPDATE 14b (13 Dec ~17:50Z): harness fix after the laptop run, PLEASE RERUN

The laptop run (gungoose) gave SPAWN ok and BOARD-driver ok, then BOARD-passenger BAD. Both problems were in the harness, not the game:
1. **The exit E right after boarding was not taken** ("E to exit when stopped / landed"), so the body was still the driver when the next seat was checked. Now `_get_out()` waits 20 frames, then waits until the vehicle is stopped (speed < 0.3 m/s, up to 240 frames). It presses a real E and checks the body is on foot, with up to 5 presses. Each seat prints `EXIT-<role> ok after N E` or `EXIT-<role> BAD ...`. A BAD exit counts as a failed seat, and then `possession.exit_vehicle()` gets the body out as a fixture so the next seat starts on foot.
2. **The vehicle was freed while the body was still seated**, which caused the "previously freed instance" errors and the control ownership assert. Now the vehicle is freed only once the body is out. If even the fixture exit fails, the run stops with `CLEANUP BAD`.

Apply: `git apply 14b_famboard_exitfix.diff` on top of 14_coyoteboard_v70.diff, or just copy `ri_famboard.gd` over tests/v70board/ri_famboard.gd. The commands are unchanged (below). In the cloud the run gets to the end with no script errors, but it cannot reach the seats without the art, so the exit path is only proven on the laptop.

---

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
