# V69 FLYIN (flyin_v69): the player flies the Drawbridge in. 10 Dec 2026

Costa 10 Dec 02:18Z: "confirmed on the fly it yourself drop in". 6 Dec: dropships fly real flight, no scripted moves. Thread "Build the fly-it-yourself drop-in". Fiction: a video game.

## v1.2 (10 Dec 12:10Z): from the top of the sky, further out
Costa 11:44Z, playing V68_2: "spawn all the way up ... simulate that you're coming from orbit". 11:52Z: "it was really short ... we can probably go even further out".
- **The ceiling:** the desert's flight box (state guard, `desert_game_node.gd`: `exterior.bounds` y -800 .. 7,200 m). Above 7,200 m the state guard stops the craft. Nothing else caps height. v1/v1.1 started 300 m above the ground, which was my own number, not the ceiling.
- **New start:** `start_alt_mode "top"` = 200 m under the box top (7,000 m world, about 6.9 km above the sand). 8.15 km out on bearing 225: `start_dist_m` 9,000 is asked, then pulled in to stay 300 m inside the battle line (+-6,000 m, `vehsweep/edge.gd beyond()`) so the 10 s Super MAC hunt never starts. 160 m/s, nose 20 deg down. Cap 360 s.
- At 20 deg down and 160 m/s (V68 flight: speed doesn't build in a dive) it sinks about 55 m/s, so about 2 min to the ground unless the pilot dives steeper.
- `ceiling_m` > 7,200 raises the box top for a higher start (default 0 = leave it). Not tried with the art: the desert fog (exponential, 0.00042) leaves about 5 % of the ground showing through 7 km of air. From the top the ground will look hazy until about 3 km. That's an eye check for P4.
- `start_alt_mode "agl"` gives back the v1.1 start (`start_agl_m` over the ground).
- New gauge row `high` (and red nofly): from the top, 30 s hands-off. It comes down 1,642 m, the state guard never stops or jumps it, it never goes over the box top, and it is still seated and holding. The `start` row now also checks the start is within 600 m of the box top. The `crash` row sets 300 m up before the disable (a 7 km fall is too long for the row).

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

## The craft (v1.1, crash lane 10 Dec)
With survival on, `survclear_v67` has already put every parked craft away: hidden, collision layers 0, `PROCESS_MODE_DISABLED` (its body and its craft-proxy stand-in are out of the physics space), parked at a pool slot at (2400, 2700). v1 flew that craft, so in the play bats it was invisible and touched nothing. **v1.1** calls `survpad.restore(craft)` and then stands it on its home pad with the desert's own `_put`. The pad is `values.home_pad`, default `A-1`, the Air Pad deck from the s4g/survpad pad list. It is lifted onto the pad's floor when the deck is higher than the sand. Log line: `FLYIN brought out of the survival pool (survclear) onto pad A-1 at (73, 46, -78)`. The start row now also fails if the craft is still put away.
If the seat entry still refuses (supports not settled on the frame it was placed), the fly-in takes the pilot seat with `possession.enter()`'s own mechanics, and the log says so.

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

Results v1.1: **10 of 10 as wanted** (6 PASS, 4 reds FAIL), `RESULTS_CLOUD_2026-12-10.txt`. Cloud cost (not PC timing; 3 desert rows sharing 4 cores): first tick (restore, seat + move) 12-16 ms, base drop collect + arm on the second tick 18-41 ms, both under the 0.6 s black fade-in; then mean 0.19-0.22 ms a tick in flight. The V67 cutscene does the same collect + arm on its first tick.

## PC rows owed (timing and the eye stay on INSTALLATION-00)
- P1 `--check`, then apply on the current V68/V69 tree. Import pass. Confirm `data/v69/flyin.json` is in the pck.
- P2 the 10 gauge rows above with the play bat env (`V68_PLAY.bat`). The cloud verdicts must match.
- P3 frame time: survival row with flyin ON vs OFF. 60 s from the menu close, with a V66final/S3 control arm in the same hold (bench drift rule). The fly-in node's own cost is in its `FLYIN done` line (first tick, then mean and max). Watch the first tick (seat, move, collecting the base drop) and the base drop's piece restores.
- P4 Costa flies it: `REACH_FLYIN_V69=on` added to PLAY.bat (with BASEDROP on). Fly in, watch the base drop ahead, land on the pad, E out, and check the waves start. Then once more crashing it on purpose.

## Known gaps and findings
- **Riders in the bay (6-player):** not built. Joiners wait at the base spawn.
- **Crash outcome is the game's:** shot down at 300 m with a dead stick, the cloud run came down `airdmg down` at 8.8 s and killed the player (`crash-dead`, the game's own respawn). The "on foot beside the wreck" path runs only for a crash the player survives: disabled and resting, or a crash-landing that locks the seat (vehsweep).
- ~~Nose-in did not crash / 0 supports~~: both were v1 flying the put-away craft (crash lane found it). With the craft restored, the same nose-in is a V58 HIT at 79 m/s, and with gscrape_v68 on it is a fatal touchdown (crash lane, crashfix_v68 APPLY.md last section).
- **Hover landing in the gauge:** a craft placed in HOVER mode in mid-air did not respond to Ctrl down (message stayed "Space · take off"). So the land row sets a touchdown instead of flying the descent. Costa's real landing uses the game's own controls.
- No new art or sound. The marker and hint use the game's default font.
