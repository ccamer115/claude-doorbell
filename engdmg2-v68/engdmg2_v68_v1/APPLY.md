# engdmg2_v68 v1: engine damage version 2 (package for Claude 1 / the PC queue)

Fiction: Project Reach is a video game. Built 9 Dec 2026 by the cloud thread "Build engine damage v2", from Claude 2's handoff
(claude-doorbell `pages`: pages/pcbatch/engdmg_handoff/ENGDMG_HANDOFF_20261209T1146Z.md) and the F1 v3 files, which are byte-identical to the laptop master.
**Gauged in cloud Godot 4.7.2 on the 28 Nov snapshot + ENGDMG hooks + F1 v3 (no art: a box stands in). Not run in the real game yet.**

## v1.6 (9 Dec ~15:20Z, driver only)
- `--bat=<PLAY.bat>` imports the bat's REACH_ env (run every row with it). Diagnostics for FLIGHT speed, pitch gain and CRAWL cause. The recover verdict judges crawl as it is at the end, not "ever".

## v1.5 (9 Dec ~14:50Z)
- Driver: e2_recover diagnostics every 0.5 s after K; a stuck pause names the visible menus. engdmg2.gd gets a diagnostic counter (e2_ticks, the down_tick calls while going down), and nothing else changes. The driver works without it (it prints -1), so fold2 can keep its engdmg2.gd for the cut.

## v1.4 (9 Dec ~14:05Z, driver only)
- REACH_VEHSWEEP_FLIGHT_V66=on in the driver defaults, as V67S4h PLAY.bat sets it (dropmode open_air(): Z works in the desert). The Z refusal was the driver missing this env, not a game bug.

## v1.3 (9 Dec ~14:20Z, driver only)
- Take-off: the game opens paused behind its Esc menu, and the blind Esc tap could re-open it, which is the start-up race. Esc is now tapped only while paused, and paused is checked before every take-off try. e2_recover now rises to 450 m.
- Z refused: not the driver, and not flight_state (it stays "parked" in hover by design). dropmode refuses hover-to-flight when `not craft.in_space` unless modes.json `bay_flight` is true, and in the 28 Nov snapshot `exterior.is_space()` returns false for the whole desert. The PC tree needs a check before anyone changes the game (see the coordinator message).

## v1.2 (9 Dec ~13:40Z, driver only; game code and gauges unchanged from v1.1, which the PC passed E2-E4)
- Take-off: a 3 s settle after boarding, then up to 6 spaced tries (fresh Space edge each), logged every second. The climb re-presses Space when it stalls.
- FLIGHT key refused in the start pad's no-fly volume: the driver hovers forward and retries the key every 2 s for up to 60 s.
- rot_r6: engdmg2 is on, so the wind-down keeps running through a Disable, and the bank is fought with D/A after the first second (v1.1 froze at 0.49 when it rolled over at 4 s).
- If take-off is still flaky, the logged lines (flight_state, landed, rise, vy, msg) will show what the controller wants; send them back.

## v1.1 (9 Dec ~13:30Z, after the first PC run x_j125)
- **E4 verdict: stale test setup, not game bugs.** The master's data has `flightdmg_v67` ON (since 3 Dec). The delta-2 arms (hover, repair, flight, and the new three arm) never forced it OFF, so on the PC they ran with F1 on and were checked against delta-2 numbers. Reproduced in the cloud with F1 ON in data: FLIGHT-SPEED 32.5 vs 42 to the decimal (F1's balanced split puts 0.458 on each wing, so one wing out leaves 54 %, not 70 %). Fix: the gauge sets `FL.override["flightdmg_v67"] = arm.begins_with("f_")` for every arm. With F1 ON in data, hover, repair, flight, three, same, pool, zones and off all PASS again. The f_ arms are the live config, and they passed on the PC.
- **three's 6.45 s "pitched over"** had the same cause (F1 has no lift rule). With F1 forced OFF it is Disabled for lift at 2.0 s as designed. F1 three-out is `f_three` (passed on the PC).
- Stale "R pressed" text in the repair arm now says K.
- **Driver:**
  - Boarding is now setup through the game's own seat entry `possession.enter(craft, false)`, falling back to the body at the door plus a real E. body.gd's walk runs only with `--walk`, because it doesn't know the desert nav.
  - "Seated" means `possession.mode == DROPSHIP`, not just the seat.
  - Every pelican in the game is a candidate, logged, because `game.dropship` can be a scripted drop-in craft.
  - Take-off logs flight_state, plane_mode, dropmode, landed and the rise command every second, and tries Space, then Z + Space, then W + Space. If a candidate never leaves the ground, the driver gets out and tries the next one.
  - Still never flown: send the `ri_flight:` lines back if it stops again.
- Live-play note with F1 on: in fast flight, WING L + REAR L does not spiral the Drawbridge, because F1 puts only 4 % of thrust on each rear engine. It behaves much like one wing out. That's a numbers question for Costa's flight, not a bug.
- PC rows for v1.1: E2 three, E4 hover/repair/flight, then E7/E8 again.

## Rulings it carries
- **Costa 9 Dec 11:54Z (decision card):** a repair that finishes while the craft is going down gives the pilot control back, and physics decides whether it recovers. Hull at zero stays final.
- Standing rules: engine damage is driven by physics and input, K repairs (5 s, with a cooldown), no flight assists, nothing is immune to damage.

## What it does (switch `engdmg2_v68`, data/v68/engdmg2.json, default OFF; env `REACH_ENGDMG2_V68=on|off` wins)
It needs `enginedmg_v66`, and through that `airdmg_v66`. **Heads-up:** `enginedmg_v66` is OFF in the fold data and in every V67S4h bat, so F1, rotorspool and this package all do nothing in play until it is turned on.
1. **RECOVER.** While the craft is Disabled by its engines (all out, rolled or pitched over, too little lift), K still starts the repair and the timer still runs. A new hook calls `EngV66.down_tick` just before the dead stick.
   - When the engine comes back before touchdown, with the hull still above its disable line, the craft is `ok` again on the engines it has.
   - Nothing levels it or pulls it up. It keeps the pose and speed the fall gave it, and the engines model restarts from the real roll (atan2, so upside down reads 120-180 deg).
   - Too little lift means it keeps sinking. Still rolled past `upset_disable_deg` means it goes straight back down.
   - The dead stick's `ds_*` fall state is cleared, so a later Disable starts fresh.
   - While the craft can still come back, the shot-out pod is not torn off: the disable zone is `eng2_l`/`eng2_r`, which keeps the jam side and skips HULLDMG `engine_out`.
2. **NOTHING IMMUNE.**
   - A round on an engine that is already out: the hull takes all of it. ENGDMG gave the hull half and the dead pod soaked the rest.
   - The engine under repair still takes hits. They come off its health when it comes back, and if they add up to its whole health the repair fails (the recharge is still spent).
3. **Gauges.** Claude 2's owed three-engine-loss arm (F1 off and on), the recover arms and the immune arm, each with a red.
4. **Real-input driver** `tests/v68/ri_flight/ri_flight.gd`: one script with rows for this package, rotorspool R6 and gscrape PC rows 5, 6, 8 and 9 (see its README.md). **Written and parse-clean, never flown**: the desert can't boot in the cloud.
5. **Text fix:** the stale "R" in `data/v66/enginedmg.json` values.repair._doc now says K.

Not in v2: per-engine lift in FLIGHT mode. The game's flight mode is throttle-sets-speed (tick_plane) with no lift at all, so an honest per-engine lift curve there needs the flight-physics job (stall speed + gravity, Costa 5 Dec), which is unscheduled. Hover already has per-engine lift (F1: thrust along each nozzle, torque about the centre of mass).

## Files
- New: `fps/v68/engdmg2/engdmg2.gd`, `data/v68/engdmg2.json`, `tests/v68/ri_flight/ri_flight.gd`, `tests/v68/ri_flight/README.md`.
- Replaced. Each must be at its base sha (laptop master, 9 Dec); the bases are in `base/`:
  - `fps/v66/enginedmg/engines.gd` 66da186f3d1b
  - `tests/v66/enginedmg/test_enginedmg.gd` f20acbb92f30
  - `data/v66/enginedmg.json` b848ecb80316
- One anchored hook line in `fps/actors/dropship/controller.gd`, before `if CrashDSV66.tick(self,dt,cmd):`.
- **ROTORSPOOL:** the patcher accepts engines.gd with or without the rotorspool hook and carries the hook over. Rotorspool's own anchor still matches exactly once in the new engines.gd, so either order works. Both orders were tested on a copy.
- **OLDMODEL:** a new flag needs a PUTBACK row or an EXEMPT entry in tests/operational/outside_frozen_*.json (enginedmg_v66 is listed there). Add `engdmg2_v68` beside it.

## Apply
```
python -I tools\patch_engdmg2_v68.py <V68 source dir> --check
python -I tools\patch_engdmg2_v68.py <V68 source dir>
python -I tools\patch_engdmg2_v68.py <V68 source dir> --revert
```

## Cloud results (Godot 4.7.2, stand-in box)
- New arms, all PASS: `three`, `f_three`, `recover`, `f_recover`, `immune`.
- Reds, each FAILs as it should: `three nothrust`, `f_three nothrust`, `recover norecover`, `f_recover norecover`, `immune immune`.
- Regression: all 13 older arms PASS with v2 OFF (zones, pool, hover, repair, flight, same, off, f_calib, f_fade, f_repair, f_twoeng, f_hullfx, f_overlay). The 10 flying ones also PASS with v2 forced ON (`ENG_E2_ALL=1`). `heli` can't run in the snapshot (no bfflight).
- Numbers: three out with F1 off is Disabled within 3 s and never comes back. In flight, three out leaves 12 m/s of 60.
- F1 three out, Space held: it still climbs while the dead engines burn down over fade_s (the Geonosis beat), then sinks at 0.06 g. It is never Disabled for lift.
- Recover from all four out: back 5.0 s after K at about -45 m/s, still sinking faster (one wing engine = 0.42 g with F1 off, 0.64 g with F1 on).
- Diagonal (F1 off): back at -48 m/s with 1.12 g, and Space with the bank fought slows the sink to -37 m/s within 3 s (from 600 m a pilot can level off).
- F1 WING L + REAR L: back while upside down, and down again within 0.5 s.

## PC rows (one Godot at a time, watchdog on, PC quiet)
Gauge: `godot --headless --fixed-fps 60 --path . --script res://tests/v66/enginedmg/test_enginedmg.gd -- --arm=<arm> [--control=<red>]`
| row | what | want |
|---|---|---|
| E1 | `--check`, then apply in a test copy | all bases and anchors OK |
| E2 | arms three, f_three, recover, f_recover, immune with real art | PASS. Read the FLIGHTDMG mass line; real-art CoM can move the f_ numbers |
| E3 | reds: three nothrust, f_three nothrust, recover norecover, f_recover norecover, immune immune | each FAIL |
| E4 | the 14 older arms (heli with REACH_BFHELI_V66=on), switch OFF | PASS as before |
| E5 | OFF = before: core gate with engdmg2_v68 off | unchanged |
| E6 | packed pck (Claude 2 owed): the gauge against the exported build, not the editor tree | engine data, K action and hooks survive export |
| E7 | real input: `ri_flight.gd --row=e2_recover` (windowed), then `--control=norecover` | PASS / FAIL. Clip with `--clip` + `--write-movie` for Costa |
| E8 | driver rows for the other packages: `rot_r6` (+`instant`), `gs_bands` (+`off`), `gs_hard` (+`nohandoff`), `gs_mix` (`--mix=<flag>` each), `gs_recover` (+`nomouse`) | see tests/v68/ri_flight/README.md |
| E9 | Claude 2 row B: desert medium FRIENDPROBE walk, enginedmg off vs on, V66final control arm in the same hold | draws/fps unchanged |

## Gaps (shipped OFF with these written down)
- Every number is a GUESS until Costa flies it.
- Recovery in hover mode hands the craft to tick_hover. The cloud showed no hidden hold (it sank on in REC-NOLIFT), but check this with real art.
- The dead stick's path model still runs the scripted sink while Disabled (the handhold Costa wants gone, freefall_v68). Seen in the cloud: a re-Disable at speed snapped vertical speed to near zero. That's not this package, but recovery makes it show more often.
- The driver rows have never run: boarding, take-off, the pitch servo and thresholds are unverified. `jetstall_v66`, `zkeep2_v67` and `freefall_v68` weren't in the snapshot, so the driver only sets their env vars.
