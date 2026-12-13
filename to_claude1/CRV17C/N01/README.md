# CRV17C N01 + N02: drop-in spawn place and time-to-base (Claude2 cloud, 13 Dec ~18:35Z). Fiction: a video game.

Tree: 8d973774 + main 895bbfae diff + I5 v3 (the current stack), sunday_lan PLAY.bat env (REACH_FLYIN_V69=on), cloud stand-ins (flat ground, no art).

## Short answer
- **The code does not spawn far and low.** On the current stack the fly-in (flyin_v69 v1.2) starts **8,150 m from pad A-1, 7,000 m up** (box top 7,200 m minus 200 m), on bearing 225, nose -20 deg, 160 m/s. Real ground on this map is at most ~277 m (desert_map.json: -50 m + 0.005 x 65535), so 7,000 m is really high.
- **"About 40 s" is right for that start.** Hands-off it passes over the pad at **37.5 s**; flown flat out (full throttle + boost through the game's own command) it is inside 400 m of the pad at **33.9 s** (the Drawbridge's boost adds 0 g in data/v69/boost.json; speed only ramps 160 -> 275 m/s). 8.15 km in 5-7 s would need 1,200-1,600 m/s.
- **So Costa's run did not start from this place.** "Far away and low" plus "base in 5-7 s" means a start about 1-1.5 km out and low. Nothing in the fly-in code on this stack produces that. No patch yet (diagnose first): the one check that settles it is on the PC.

## Ask for the PC (one grep, no run)
In the play log of the run Costa played (play_last.log, survival_host.log or survival_join.log next to the bat), find the first of these lines:
- `FLYIN start: ... m from the pad, ... m up (world ... m, box top ... m)`: the fly-in ran. Its numbers say where it really started.
- `DROPIN start: craft ..., path 1707 m, lands 28.0 s`: the fly-in was OFF and the old V67 cutscene ran (it starts 1,700 m out and 180 m up, which is "far and low"). PLAY_SAFE.bat sets `REACH_FLYIN_V69=off`, so a PLAY_SAFE run looks exactly like this.
- `FLYIN no free Drawbridge` or `outcome no-seat`: the fly-in fell back to the base spawn.
- Also say which bat Costa started (PLAY, PLAY_SAFE, SURVIVAL_HOST or SURVIVAL_JOIN). A LAN joiner plays no fly-in of its own (dropin.gd:73) and waits at the base.

## Measured (logs/)
| run | start | at the pad | notes |
|---|---|---|---|
| hands-off (flyin_handsoff_trace.log) | 8,072 m out, y 6,971 at t=0 | passes over at 37.5 s, y 3,912 | state play/fly the whole time, seated, chase camera 48-68 m behind |
| W+Shift held (flyin_keys_w.log) | same | within 400 m at 36.5 s | same path as hands-off |
| W+Shift + nose-down mouse (flyin_keys_dive.log) | same | 36.5 s | pitch stays -20 deg |
| Space held 0.33 s at 2 s (flyin_keys_space.log) | same | (not reached in 29 s) | small change only |
| V67 cutscene, fly-in off (CRV17/15 log) | path 1,707 m, 180 m up | lands 28.0 s, hands over 29.2 s | the scripted shot, nobody flies |

## Note on the key arms
The gauge runs in QA mode, so real keys are not read (demo.gd uses test_command): the W/Space/mouse arms above are really hands-off. The two rows below drive the game's own command instead (trace_cmd.gd).
| run | at the pad |
|---|---|
| full throttle + boost, nose kept at -20 deg (flyin_cmd_full.log) | within 400 m at **33.9 s** (275 m/s at the end) |
| full throttle + boost, nose pushed to ~-45 deg (flyin_cmd_dive45.log) | hits the ground 1,055 m short at 36.8 s (316 m/s) |
So the fastest real run from the v1.2 start is about 34 s. 5-7 s cannot happen from there.

## If Costa wants a different start
His 10 Dec words were "spawn all the way up ... coming from orbit". v1.2 read that as "at the top of the flight box, 8 km out". If he means "high, close, above the base", that is a data change (start_dist_m, start_pitch_deg in data/v69/flyin.json), not a fix: for example 2,000 m out at 7,000 m with the nose -60 deg. That is a ~30-40 s dive, and he has to pull out himself (no assists). It is his call. I can send it as a switch once the PC log line says what actually ran.

## Files
logs/ (the traces above), tools/trace_flyin.gd, tools/trace_keys.gd, tools/trace_cmd.gd (test-only scratch, extend tests/v69flyin/ri_flyin.gd), tools/envrun.sh (exports a bat's `set "REACH_..."` lines, then runs godot).
