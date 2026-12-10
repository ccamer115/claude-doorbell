# V69 FLYIN (flyin_v69): the player flies the Drawbridge in. 10 Dec 2026

Costa 10 Dec 02:18Z: "confirmed on the fly it yourself drop in". 6 Dec: dropships fly real flight, no scripted moves. Thread "Build the fly-it-yourself drop-in". Fiction: a video game.

## What it does (switch ON)
The opening menu closes and the player is already in the Drawbridge's pilot seat, out over the desert, nose on Firebase Anvil, in FLIGHT mode at speed. From there it is the game's own flight: its own controller and keys, and whatever flight switches are on (stall flight, Shift boost, crash, engine damage). No rails and no assists.
- **Start (default):** 3.6 km south-west of the pad, 300 m above the highest ground on the first 800 m of the way in, 115 m/s, nose 3 deg down. That is about 35 s of flying at cruise.
- **Pad marker** "ANVIL PAD 2.4 km" over the pad, hidden inside 120 m. An 8 s hint line: "Fly to Firebase Anvil · Shift boost · Space to land · E to get out". It fades in from black over 0.6 s.
- **Base drop:** with `basedrop_v67` on, Anvil's buildings wait in the sky. They start dropping when the craft comes within 1.6 km of the pad (or at 45 s), so the pilot watches the base come down ahead. Within 350 m everything is forced home, so the pad has collision to land on.
- **Hand-over (run clock starts):** the player gets out of the craft. That means landing anywhere and pressing E, or bailing out. Until then `holding()` is true, so the survival clock, crash objective and waves wait.
- **Crash (`crash_mode`):** `wreck` (default) stands the player up 9 m beside the wreck after 2.5 s, and the run starts there. `base` puts the player at the base spawn. `retry` flies it again from the top (at most 2 times). If the crash kills the player, the game's own death and respawn take over (outcome `crash-dead`), and the run starts.
- **Cap:** at 240 s the run clock starts anyway. Nothing is moved and the player keeps flying.
- **`start_mode: "pad"`:** the player starts seated on the pad, for later runs (talk page Q2). The clock starts at E out.
- **Six players:** the host flies. A joiner runs no fly-in of its own (the NETFIX in dropin.gd start()). It waits at the base spawn, frozen until the host is done, because net world.gd reads this node as "DropInV67" (`state`, `spawn_at`, `_spawn_point()`). **Riders in the bay are not built.** They need network seats.
- **Old skip kept:** `finish(true)` (what tests/v67surv/dropin_wait.gd and the survival probes call) puts the player on foot at the base spawn and parks the craft back on its pad. Existing probes still work with the switch ON.
- OFF: nothing new runs, and the V67 cutscene plays exactly as before.

## Files
`files/` holds new files only; `tools/patch_flyin_v69.py <tree>` copies them and makes 2 hook edits in `fps/v67/dropin/dropin.gd` (`--check` first; idempotent):
1. `static func on()` also returns true for `flyin_v69` (so desert_game_node's existing hook calls start()).
2. `start()`, after the NETFIX client return: `if flyin_v69: return FlyIn.start(g, desert_node)`.
- `data/v69/flyin.json`: the switch `flyin_v69` (false) plus every number. Env `REACH_FLYIN_V69=on|off` wins. Reds use `REACH_FLYIN_CONTROL`.
- `fps/v69/flyin/flyin.gd`, `fps/v69/flyin/loader.gd`
- `tests/v69flyin/ri_flyin.gd` (gauge), `tests/v69flyin/README.md`

## Seat note
The pad craft is not ticked by the desert's idle rule at load, so its supports are stale (support_count 0) and `possession.enter()` refuses it ("stop / land first"). The fly-in then takes the pilot seat with enter()'s own mechanics (seat, occupied, mode, set_active(false), seat_anchor, cancel_inputs, select_controlled_camera). The log line `FLYIN seat entry refused (...): taking the pilot seat directly` says when.

## Gauge (cloud, real V68 fold2 desert, V68_PLAY.bat env, Godot 4.7.2 headless)
`godot --headless --fixed-fps 60 --path . --script res://tests/v69flyin/ri_flyin.gd -- --row=<row> [--control=<red>]`
| row | wants | red (must FAIL) |
|---|---|---|
| start | seated (DROPSHIP), >= 3 km out, >= 250 m up, >= 100 m/s, FLIGHT, not held, holding; then 5 s on its own controller: >= 350 m flown, still seated, survival clock 0 | noseat, nofly |
| land | SETUP: craft parked back on its pad, pilot seated (= touchdown). Base drop home, still holding before E; a real E -> on foot, outcome landed, survival clock runs | nohand |
| crash | 1 s in, the game's own `AirDmg.disable` (shot down, dead stick) at 300 m; no keys. Within 90 s: a crash seen, outcome crash-*, holding false (crash-wreck: on foot within 40 m of the wreck) | nocrash |
| cap | cap_s 8: handed over at 8 s +- 0.5, still seated, outcome cap | |
| skip | finish(true): on foot at the base spawn (<= 2 m), craft back on its pad (<= 1 m), holding false | |
| off | switch off: the V67 cutscene node runs, no seat taken | |

Results: **10 of 10 as wanted** (6 PASS, 4 reds FAIL), `RESULTS_CLOUD_2026-12-10.txt`. Cloud cost (not PC timing): first tick (seat + move) 12.6-15.9 ms, base drop collect + arm on the second tick 17.8-20.9 ms, both under the 0.6 s black fade-in; then mean 0.19-0.22 ms a tick in flight. The V67 cutscene does the same collect + arm on its first tick.

## PC rows owed (timing and the eye stay on INSTALLATION-00)
- P1 `--check`, then apply on the current V68/V69 tree. Import pass. Confirm `data/v69/flyin.json` is in the pck.
- P2 the 10 gauge rows above with the play bat env (`V68_PLAY.bat`). The cloud verdicts must match.
- P3 frame time: survival row with flyin ON vs OFF. 60 s from the menu close, with a V66final/S3 control arm in the same hold (bench drift rule). The fly-in node's own cost is in its `FLYIN done` line (first tick, then mean and max). Watch the first tick (seat, move, collecting the base drop) and the base drop's piece restores.
- P4 Costa flies it: `REACH_FLYIN_V69=on` added to PLAY.bat (with BASEDROP on). Fly in, watch the base drop ahead, land on the pad, E out, and check the waves start. Then once more crashing it on purpose.

## Known gaps and findings
- **Riders in the bay (6-player):** not built. Joiners wait at the base spawn.
- **Crash outcome is the game's:** shot down at 300 m with a dead stick, the cloud run came down `airdmg down` at 8.8 s and killed the player (`crash-dead`, the game's own respawn). The "on foot beside the wreck" path runs only for a crash the player survives: disabled and resting, or a crash-landing that locks the seat (vehsweep).
- **Finding (set-up try, not a gauge):** placed 70 m up, nose 40 deg down at 117 m/s with no damage, the Drawbridge did not crash. It slid to a stop about 15 m above the terrain height over 4 s with AirDmg "ok". That is for the crash lane to look at.
- **Hover landing in the gauge:** a craft placed in HOVER mode in mid-air did not respond to Ctrl down (message stayed "Space · take off"). So the land row sets a touchdown instead of flying the descent. Costa's real landing uses the game's own controls.
- No new art or sound. The marker and hint use the game's default font.
