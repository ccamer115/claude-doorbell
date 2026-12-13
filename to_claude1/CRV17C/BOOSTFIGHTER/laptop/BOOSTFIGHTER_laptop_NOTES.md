# BOOSTFIGHTER laptop answers (L0, CostasPC, 13 Dec 2026 ~21:35Z). Fiction: a video game.

Files are next to this note, with the prefix BOOSTFIGHTER_laptop_:
- the rig `video_boost.gd`;
- the Bombard and Moth Shift logs `longsword_new.log`, `longsword_now.log`, `banshee_new.log`, `banshee_now.log`;
- an earlier dry run with the gates per line, `v7_longsword.log`;
- the tree state, `TREE.txt`.

## Headline (measured in today's final takes, after the plane-mode fix)
- **Moth (banshee):** a real Shift DID boost in plane mode. The rig forced 0 frames, and boost_active went true from the real key alone.
- **Bombard (longsword):** a real Shift did NOT boost, with plane_mode true and flight_state "flight" logged. Across the 2.5 s Shift phase:
  - boost_active stayed false; the rig forced it on for all 75 frames.
  - The per-line gates all read true: occupied, boost_ready, boostEnabled, throttle 1.0, charge 1.0, plane, and Input.is_action_pressed("boost").
- The earlier Moth takes (no Z press, before plane mode was checked) also showed no boost, which fits the cloud's hover explanation.

## 1. Rig and logs
- `tests/crv17b/video_boost.gd`, extends `tests/v68engfx/probe_engfx.gd` (its _initialize: Tests row v66_desert_play_medium env, `REACH_DESERT_ARM=nowaves`, main.tscn).
- Lines print every 15 frames: `BOOSTVIDEO <craft> <phase> f=<frame> boost_active=... flight_state=... throttle=... speed=... charge=... occ=... ready=... act=<Input boost pressed> en=<boostEnabled> plane=<plane_mode()>`.
- **boost_active is read from the seated craft** (`_c`, picked from game.aircraft by actor_id, the same object as possession.seat), not from game.dropship.

## 2. Tree
- b0b31650 tracked zip + `main_from_b0b31650.diff` + `ac57a0e2_to_8d973774.diff`, so main 8d973774.
- Plus CRV17 00_switches, CRV17 16, CRV17B c2b_00_switches, 14_coyoteboard_v70, 14b_famboard_exitfix, 15_boostfx_v70.
- Plus the laptop master overlay (art, native DLLs). Imported, 0 SCRIPT ERROR.
- The tree is a fresh `git init` with no commits, so there's no HEAD. See TREE.txt for the diff list with sha256.

## 3. Key sequence: STAGED, not a real takeoff
1. Desert loads. The rig waits for the load screen, DesLoadV66 and the warmers (probe_engfx _wait_ready), then runs unpause_v66.
2. **Fixture boarding:**
   - The player starts seated in the start Pelican; possession.exit_vehicle() gets out.
   - The body is warped to the Bombard's board_anchor.
   - possession.enter(craft, false).
   - Before entering: velocity 0 and landed true.
3. **Warp:** the craft is moved +80 m up and given a level basis, velocity 0, landed false. The cp66_proxy transform is synced, then reset_physics_interpolation.
4. Mode: `dropmode_v65.set_mode(c, "flight")` if the craft has dropmode, else `flight_state = "flight"`. Then **a real Z** (up to 3 taps, 90 frames apart) until `plane_mode()` is true. Logged: `plane_mode true flight_state flight`.
5. `game.awaiting_release = false` (the seat-entry key latch; no key was held).
6. **Real W held** from here on (throttle reaches 1.0, logged).
7. **The rig ALSO writes `c.velocity = -basis.z * (0.6 * tuning.maximum)` every process frame.** This is a fixture to fly level. It may interfere with the flight path's own state. Note that the logged speed (~65 m/s) is far below the 180 the rig asks for, so the flight tick overrides it.
8. Phases: settle 120 frames, boost_off 90 (W only), **boost_on 75 (W + real Shift)**, after 60 (Shift up), all at --fixed-fps 30.
9. The camera is fixed for the clip: the director's own camera, with target null, placed behind; aim_v58 set to "angled" and then null; craft.visible and model.visible forced on. None of this touches input.

## 4. How keys were sent
- `tools/realinput/ri.gd` `RI.key(code, pressed)` / `RI.tap`, which calls `_send` → **Input.parse_input_event(InputEventKey)**, plus Input.flush_buffered_events when riflush_v64 is on.
- No real keyboard. The window is not focused (windowed, Dummy audio); the rig re-unpauses on a focus-loss pause.

## 5. Env
- `rec.sh` unsets every REACH_* first, then sets `REACH_NOGRAB=1`.
- The NOW arm also sets `REACH_BOOSTFX_V70=off`.
- The rig's _initialize applies the Tests row v66_desert_play_medium env (only keys not already set) and `REACH_DESERT_ARM=nowaves`.
- **Not PLAY_SAFE.**
- Command: `godot --path . --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --audio-driver Dummy --write-movie <x>.avi --script res://tests/crv17b/video_boost.gd -- --craft=longsword`

## Next on the laptop
I'll run CRV17C/BOOSTFIGHTER realpath.gd (`--actor=longsword`, then banshee) on this tree, before the v3 rows.
