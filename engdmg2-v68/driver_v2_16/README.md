# tests/v68/ri_flight: real-input flight driver (fiction: a video game)

One script, one row per run: `ri_flight.gd`. Pilot actions only through `Input.parse_input_event` (`tools/realinput/ri.gd`: `RI.key/tap/hold/look`).
The craft is never placed and its state never set. Enemy damage goes through the game's own `VehDmg.soldier_round` on the shape a real ray met.
Each run prints one final line `RIFLIGHT-<ROW>: PASS|FAIL|SKIP <numbers>` (other lines start `ri_flight:`), then quits. Watchdog 240 s (`--watchdog=<s>`).
Needs a windowed run (the game reads real key events), not `--headless`.

```
godot --audio-driver Dummy --path . --script res://tests/v68/ri_flight/ri_flight.gd -- --row=<row> [--control=<red>] [--clip] [--mix=<flag>] [--alt=<m>] [--watchdog=<s>]
```

Common env set by the driver before the game boots: `REACH_DESERTGAME_V66`, `REACH_AIRDMG_V66`, `REACH_ENGINEDMG_V66`, `REACH_FLIGHTDMG_V67`, the CRAFTW1 roster/walk
switches (as ri_desert.gd), `REACH_DESERT_SOLDIERS=4` (fewest allowed, so nobody shoots the craft). Plus each row's own (below).

Boarding: the Drawbridge is `game.dropship` (actor id `pelican`). Tier 1 walks from the start with `body.gd` (W + mouse) and presses E; tier 2 places the BODY
14 m from the door (setup, as ri_desert.gd) and walks; tier 3 places the body at the door and presses E. The tier used is printed (`board=`). Then Space held to the
row's altitude (hover).

| row | switches | needs in the tree (else SKIP) | PASS | red |
|---|---|---|---|---|
| `e2_recover` | `REACH_ENGDMG2_V68=on` | `fps/v68/engdmg2/engdmg2.gd`, `engines.gd` mentions engdmg2 | 250 m (`--alt`), all four engines shot out (wing_l, rear_l, wing_r, rear_r), AirDmg `disabled`, one K tap, hands off up to 7 s: state `ok` and `recovered_n >= 1` before touchdown | `--control=norecover` (`REACH_ENGDMG2_CONTROL`) must FAIL |
| `rot_r6` | `REACH_ROTORSPOOL_V68=on` | `fps/v68/rotorspool/{rotorspool,loader}.gd`, `engines.gd` mentions rotorspool | 80 m hover, WING L out, `e.a` every 0.5 s for 7 s on the line `max(0.2, 1-0.16 t)` +-0.08 (0.84 @1 s, 0.2 @5 s, holds @7 s), and the hull rolls toward the dead (left) side: roll max > 1.5 deg, ends > 0 | `--control=instant` must FAIL |
| `gs_bands` | `REACH_GSCRAPE_V68=on` | `fps/v68/gscrape/gscrape.gd`, `data/v68/gscrape.json`, `controller.gd` mentions gscrape | Z to FLIGHT, W held to 52+ m/s, passes at -2, -5, -8, -12, -16 deg (level at 10+5|a| m AGL, then mouse pitch-down, pull-up between): `GScrape.log_rows` has kiss and scrape (strike reported, not required), no `crash_state == "crawl"` | `--control=off` (`REACH_GSCRAPE_V68=off`) must FAIL |
| `gs_hard` | same | same | dive at -38 deg from 150 m: a `hard` row, AirDmg `down`/`gone` within 15 s, `AirDmg.st(c).touch` (the crash system's touchdown record) present | `--control=nohandoff` (`REACH_GSCRAPE_CONTROL`; the hard row is logged but the crash system never gets it) must FAIL; `off` also FAILs |
| `gs_mix` | the five flags on: `REACH_FLYFEEL_V65`, `REACH_JETSTALL_V66`, `REACH_ZKEEP2_V67`, `REACH_FLIGHTDMG_V67`, `REACH_FREEFALL_V68` | same as gs_bands | a strike row (passes -13, -15, -11, -17 deg), then a real mouse pull-up: state `ok`, no crawl, vy > 1 m/s, 12 m above the strike height, 25+ m/s, for 0.5 s, within 10 s | `--control=nobounce` or `nomouse` |
| `gs_recover` | gscrape on | same | the same strike then pull-up (RI.look negative y, closed loop to +12 deg) | `--control=nomouse` (no pull-up sent) must FAIL |

`gs_mix` default is all five flags at once. `--mix=<flag>` (e.g. `--mix=flyfeel_v65`) turns on that one only, so five sub-runs isolate a culprit.
The output notes, per flag, whether its name occurs anywhere in `data/` or `fps/`. In the 28 Nov snapshot tree (/tmp/eng2) `jetstall_v66`, `zkeep2_v67` and
`freefall_v68` do NOT occur (no gate, no env reader); the driver still sets the env var (harmless) and says so in the output. Not invented: nothing is simulated for them.

`--clip`: prints a reminder to run the PC with `--write-movie <path>.avi --fixed-fps 60`. No capture is implemented. The craft seat already uses the game's chase camera
(CameraDirector spring arm), which is left as is.

## Assumptions to check on the PC
- Keys: Space rise, W throttle, K = `engine_repair`, Z = DROPMODE hover/flight (`fps/v65/dropmode/loader.gd key_code()`, read at run time), E use. Mouse down (+y) = nose down.
- Pitch is closed-loop: one `RI.look` per physics frame toward a target pitch, using the craft's pose and `pitch_pending` as sensors; the stick gain (rad/px) is measured once in FLIGHT (`pitch stick gain` line). If it prints the "window-scale estimate" note the measurement failed.
- Bank sign: `basis.x.y > 0` means the left side is down (as `_fly_fight` in test_enginedmg.gd).
- e2_recover rises to 250 m by default (free fall ~7 s, the repair 5 s); `--alt=400` if touchdown still comes first.
- The strike passes need ~60 m/s (the measured top speed); thresholds assume the data's bands (score = sink + 0.015 (slide - 60)).
- Dune terrain height is read from `sim/v66/desert/terrain.gd height_at` for AGL (sensor only).

## What ran in the cloud (Godot 4.7.2, headless, snapshot tree without desert terrain data)
- `--check-only`: clean.
- `rot_r6`: `RIFLIGHT-ROT_R6: SKIP missing file in this tree: res://fps/v68/rotorspool/rotorspool.gd`.
- `e2_recover`: the desert game cannot boot here (terrain heightmap missing: `terrain.gd:31/44` errors, null nodes in controller/rifle, then a heap-corruption crash in Godot before the driver reaches boarding; `probe_craft.gd` dies the same way). No result line. Everything past the boot is unrun, in the cloud: boarding, take-off, shooting, pitch servo, all gs rows.
- gs_* rows would SKIP here (gscrape files are on a branch, not in the tree).

## v1.2 (9 Dec, after PC run 2)
- Take-off: 3 s seat settle, then up to 6 tries 1 s apart (fresh Space edge + 3 s hold; Z on try 3, a W touch on try 4), each second logged with vy.
- Climb: logged every 2 s; a 3 s stall lets go of Space and presses it again (up to 4 times).
- FLIGHT key refused in a no-fly volume ("no room to fly in the hangar"): hover forward on W, height held with Space/Ctrl, the key retried every 2 s for up to 60 s.
- rot_r6: also turns on engdmg2_v68, so the wind-down keeps running while the craft is going down. After the first second the bank is fought with D/A, and "banks toward the dead side" is read in that first second.

## v1.3 (9 Dec, after PC run 3)
- Take-off race: the game opens PAUSED behind its Esc menu, and the old blind Esc tap could open the menu instead of closing it, so the craft was never ticked (vy 0.00 with rise true). Esc is now tapped only while game.paused is true, checked afterwards, and checked again before every take-off try. The lift lines log `paused`.
- e2_recover rises to 450 m by default. From 255 m it touched down before the repair finished.
- "flight_state parked" while hovering is normal: only the FLIGHT tick (tick_plane) moves flight_state off parked. The Z refusal comes from dropmode's hangar rule `not craft.in_space`, and exterior.gd is_space() returns false for the whole desert ("the desert has sky, not space"), at least in the 28 Nov snapshot. See APPLY v1.3.
- v1.4: REACH_VEHSWEEP_FLIGHT_V66=on in the driver's defaults (PLAY.bat sets it; dropmode's open_air() lets Z work in the desert).
- v1.5: e2_recover logs the repair and craft state every 0.5 s after K (rep_t, state, hull vs disable line, touch, paused, mode, events, e2_ticks), and a stuck pause logs the mode, health and visible menus. e2_ticks needs the v1.5 engdmg2.gd (a counter only); without it the driver prints -1.
- v1.6: `--bat=<path to PLAY.bat>` applies every `set REACH_*=` line of that bat before boot, so the flags match real play (the row's own switches and REACH_DESERT_SOLDIERS still win). FLIGHT logs throttle, move, crash_state, tuning and the message every second. Pitch gain falls back to the nose's measured movement. CRAWL entries and exits are logged with the message that caused them (HIT = a contact the V58 rule saw; STUCK = the stuck rule). The gs_mix/gs_recover verdict judges crawl as it is at the end, since the game clears it after free_s; gs_bands keeps "no CRAWL at all" (gscrape's row 5 rule).

- v1.7: with `--bat`, REACH_SURVIVAL_V67 is forced off (the S4h bat turns survival on and the only craft is the drop-in in plane_mode; the seat refuses). `--keep-survival` keeps the bat value.
- v1.8: boarding picks a USABLE Drawbridge (parked: plane_mode false, not occupied, within 400 m; nearest first). If none, it spawns its own `ri_drawbridge` 35 m ahead of the player (controller.gd + setup(game.tuning.dropship), the way demo.gd makes game.dropship; added to game.aircraft/vehicles so it is ticked and gets ground collision). `--own` always spawns, `--no-own` never (old behaviour). Look for the `own spawn:` line. Cloud: parse-checked only (no desert art here).
- v1.9: own spawn picks the flattest spot on a ring 30-80 m round the player, settles onto its gear like mgr.gd _respawn (all 4 supports), then stop / landed / parked, and extends audio.gd's per-vehicle tables (v1.8 gave 97 out-of-bounds errors at audio.gd:219). A refused seat entry now logs every can_exit() part.
- v2.0: support_count() casts one ray per gear foot, 0.15 m above to 0.48 m below, and wants a surface under ~25 deg; boarding needs all 4. Own spawn now scores spots (ring 20-400 m, 24 directions) on the ground under its own gear, settles, and if still not on all four lays a test-only flat pad (StaticBody3D layer 1, 30 x 30 m, `ri_test_pad`) and settles on that. Log: `own spawn: gear-ground spread .., test pad .., supports ..` and `supports after 30 frames`.
- v2.1: (1) shoot() hits the engine's own box by its shape index (engines.gd node Eng66_<id>), the fixed ray is only a fallback (PC v2.0: rear_r missed). (2) _unpause: from the 3rd try, an open Esc menu is shut with its own close_menu(); from the 5th, game.paused / tree pause are cleared (setup, logged). (3) gs passes pick the angle from the sink wanted (gs_bands 2.5/3.5/7/8.5/14 m/s; gs_mix/gs_recover 13/15/11.5/17) and fly over a test-only flat strip (200 m x 3 km, `ri_test_strip`, top 1 m over the highest sand) so the dune face no longer sets sink and tilt; `--dunes` = no strip. Each dive logs why it ended.
- v2.2: _unpause sends no Esc taps (they toggled the menu back open): an open Esc menu is shut with its close_menu(), else demo.set_paused(false), which also unpauses every vehicle (v2.1's raw game.paused = false left the craft paused, so Space did nothing). Logs window focus when a pause comes back. Strike recovery levels the wings with D/A while pulling up, and logs every gscrape row (sink, slide, tilt, score, part).
- v2.3: controller.gd starts with `paused := true` and demo.set_paused(false) only reaches crafts that already existed, so the own spawn now calls craft.set_paused(false), and each lift try checks the craft's own pause (logged). Lift tries no longer press Z or W (Z put it in FLIGHT, where Space is take off / land), and a stalled climb in FLIGHT mode stops instead of pressing Space again. Lift lines log craft paused + game awaiting_release.
- v2.4: (1) demo.cancel_inputs (every set_paused) sets awaiting_release, and a held key never clears it, so take-off waits with every key up and re-presses Space if it comes on mid-hold (logged with pause_transitions). (2) gs_bands / gs_mix / gs_recover hold ~60 m/s with W/S (v2.3 kept W held from to_flight: passes ran at 170-208 m/s, so -0.7 deg already gave HARD).
- v2.5: settle gate after boot: no input until the game has gone 3 s with no pause change (pause_transitions steady) and is running, unpausing as needed, up to 30 s (the desert re-opens the Esc menu for its first ~600 frames; MOTH_V68d's fix). New function _settle_gate(); no other interface change.
- v2.6: the gs speed hold steers the throttle (to gs_speed / tuning.maximum) with W/S instead of chasing the speed (v2.5 overshot to 90 m/s). No interface change.
- v2.7: test strip 400 m wide; every GSCRAPE and CRAWL line says where the craft is on the strip (x across, z along, OFF if off it). Note: the Drawbridge cannot fly under 90 m/s in FLIGHT (minspeed_v571 floor), so the gs passes run at 90 and sink_deg() sizes the angle from that.
- v2.8: before laying a strip the craft climbs to 70 m; if a dune ahead still leaves it under 20 m over the strip top, it climbs over the top and lays it again (twice at most), so no pass falls back to the sand.
- v2.9: the take-off climb cap scales with the target height: max(60 s, alt / 4 m/s + 30 s) (was a flat 60 s, about 565 m at 7.8 m/s; stallflight climbs to 900 and 2,500 m).
- v2.10: strip retries climb by absolute height (to the strip top + 40 m, 12 deg nose up, up to 60 s), level 2 s, then lay again, 3 tries (v2.9's AGL climb never caught up with dunes rising 50 m ahead).
- v2.11: gs_bands flies kiss, scrape, strike first (sinks 2.5, 7, 14; spares 3.5, 8.5 after). Every pass logs hull % and engines out; any hull drop over 2 % in one frame is logged with AGL, speed and strip position.
- v2.12: the strip corridor is ray-scanned (every 20 m, 9 across) for rocks, walls or buildings standing above the sand (the height map has none); the strip's top goes over the tallest, which is logged. HULL lines add crash_closing and the craft's message.
- v2.13: before each strip, if its far end would pass +-3,500 m (edge_m), the craft yaws with the mouse (A/D keep it level) until the nose points at the map centre (v2.11/v2.12 flew straight for km and the out-of-bounds fire disabled it at the same spot both runs). Pass and HULL lines give the absolute position.
- v2.14: gs_bands fails on a crawl only if it came before the first strike (kiss and scrape must never crawl); a crawl after the strike is reported ("after it") and left to gs_recover.

## v2.15 (10 Dec, after PC ds14)
- CAUSE of "no candidate Drawbridge ... left the ground" on the PC: the play bat turns on REACH_DROPIN_V67 / REACH_BASEDROP_V67. The drop-in cutscene
  (fps/v67/dropin/dropin.gd `_hold_body`) sets `game.awaiting_release = true` on EVERY tick while it plays (~26-29 s of game time), so every key the
  driver held was zeroed, and it places the body at the end. All six lift tries fell inside it on the PC; in the cloud the last try landed 0.1 s after it
  ended, by luck (cloud v2.15 log: 352 re-arms in one run before the gate, 0 after). Not the focus-out pause.
- `_dropin_gate()`: after the settle gate, waits (game time, up to 120 s) until `dropin.gd holding(game)` is false, logged as `drop-in gate: waited N s`.
- KEY GUARD (`_guard_tick`, every physics frame from boot): a pause the driver did not make is undone at once (Esc menu `close_menu()`, else
  `demo.set_paused(false)`, and the craft's own pause); whenever `awaiting_release` comes on, the keys the driver holds (`want`, set by `_key()`) are let go
  and pressed again as soon as it clears, with no cap; held keys the OS dropped are pressed again. Each rising edge logs a `KEYGUARD:` line with pause
  count, focus, seat, messages, health, menus and which keys Input thinks are down (first 40). Window focus in/out is logged.
- Timed row loops (climb, flight, e2 repair wait, gs passes, lift) count game time: frames while the game is paused are waited out, not counted.
- Boot lines: `GSSTUCK applied: controller holds_slide line ..., gscrape.gd func holds_slide ..., REACH_GSSTUCK_V68=...` and `DSGROUND applied: ...`.
- e2_recover FAIL text adds the DSGROUND note when ds_grounded is true in the air (PC E7 at 290 m: the known bug, E7 runs with dsground off; G5 has it on).
- Final line adds `keyguard=edges/repress/unpause/focus_out/dropped/paused_frames`.
- Cloud proof only: `--chaos` calls game.cancel_inputs() every 0.7 s and game.set_paused(true) every 4 s after the settle gate; `--no-guard` is its red
  (v2.14 behaviour: stuck at boarding until the watchdog, as the PC was).

## v2.16 (10 Dec, after PC ds15)
- E7 explained: E7 ran on the tree BEFORE the dsground delta (G1); that engdmg2.gd's recovery check trusted ds_grounded, which a HOVER disable sets
  wrongly ("grounded" at 290 m). The delta's recovery check asks the ground itself and does NOT depend on the dsground_v68 switch, so e2_recover passes
  with the delta whether the switch is on or off: G5 "dsoff" (which set nothing anyway; the delta's data file has dsground_v68 false, the cloud fold2 true)
  can't be a control. ds_grounded itself only matters at touchdown (mgr.gd: "disabled while parked" = blows up where it lands).
- NEW ROW `e2_touch` (DSGROUND's real-input control): hover at 12 m, all four engines shot out, no repair, hands off to the touchdown.
  PASS = the crash system judges the landing (outcome hard/belly/...). Red: REACH_DSGROUND_V68=off -> outcome 'grounded' -> FAIL.
- gs_bands route (PC ds15 and cloud: after the turn for home the craft flew into something tall off the strip; passes ran off the strip's end or side):
  obstacle-aware height hold (rays down 800 m ahead along the velocity; climbs to clear anything standing over the sand by 30 m), 4 s wings-level
  settle after the turn before laying the strip, the strip is laid again if the approach misses it, wings held level in passes and level-offs, and a pass
  that leaves the strip or is not over it pulls out and is flown again (up to 2 retries per sink).
- e2_recover FAIL note no longer blames dsground for a refused recovery.
