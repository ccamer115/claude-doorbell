# BOOSTFIGHTER: why the laptop's real Shift shows no boost on the Bombard and the Moth (diagnosis only, no fix)

Written Sun 13 Dec, about 21:02Z, in the cloud. Fiction: a video game.

**Status:** the laptop's rig log, tree sha and key method had not reached `CRV17C/BOOSTFIGHTER/laptop/` when this was written (I asked for them at about 20:56Z). Everything below is cloud-measured or read from the code. The last section lists the checks that would settle it.

## 1. My 179/180 was staged. A real flight path in the cloud boosts too.
- The earlier 179/180 (README.md) **skipped the takeoff**. It warped the craft 80 m up, forced FLIGHT, and set throttle 1.0, plane_speed and velocity directly.
- I re-ran it the real way: `logs/realpath/realpath.gd`, on v3 + 895 + N1b + diff-03 with real keys through tools/realinput/ri.gd. The Moth was parked and boarded, then:
  1. Space held 15 s: takeoff, then HOVER.
  2. Space + W: nose down, building speed.
  3. Z tapped: FLIGHT at 50 m/s.
  4. W held: the throttle builds.
  5. W + Shift.

| run | path | Shift ticks with boost_active | what was seen |
|---|---|---|---|
| rp_b1 | Z at 50 m/s, then W 0.5 s, then W+Shift | **239 / 240** | thr 0.57 → 1.00, speed 51 → 115 m/s, charge drains 0.96 → 0.08 |
| rp_b2 | Z at 39 m/s, then W 1 s, then W+Shift | 127 / 240 | true until the dive hit the ground (y 4) and the pilot came out (occ=false) |
| rp_banshee_150 (Shift held late) | Z low, then W 4 s | 0 / 240 | **crashed before Shift** (in FLIGHT at low speed it stalls and sinks), occ=false, PARKED |
| rp_longsword | W takeoff roll | 0 / 240 | **the roll hit something at 46 m/s** ("STUCK · CRAWL", cloud stand-in ground, no art). The pilot was out before Shift |

So on this tree, a real takeoff with Z and then W+Shift **does** boost the Moth in FLIGHT. The cloud zeros (rp_banshee_150, rp_longsword) are all the same mistake: the craft was already down or unseated when Shift came. That is the first thing to rule out on the laptop.

## 2. Every writer of `boost_active` in FLIGHT, and what clears it
`fps/vehicles/flight_plane.gd:132`:

`boost_active = occupied and flight_state=="flight" and not braking and not crawling and throttle>0.1 and boostEnabled and boost_held and boost_charge>0 and boost_ready`

Then these can overwrite it in the same tick:

| writer | clears boost when | can it hit the laptop's case? |
|---|---|---|
| flight_plane.gd:90 | flight_state "parked" (returns before :132) | yes, if the craft never left PARKED. A Bombard boarded but not rolled stays "parked" (its message reads "PARKED · W roll") |
| flight_plane.gd:146 → flyfeel.gd:140 (FLYFEEL profile) | the gate needs **in_space**, a FLYFEEL profile and speed over the floor | not in the desert, unless the "/" key flipped FLYFEEL (FLYFEEL-FLIP is printed in the log) |
| rolltakeoff.gd:363 / :487, then boost.gd:250 roll_done | the takeoff roll (rt69 roll true). There, boost comes from boost.gd's own burn | yes, during the roll. The Bombard's roll boost needs throttle > 0.1 (W) and not braking |
| deadstick.gd:101, airdmg | a disabled (dead-stick) craft | only after damage |
| settle.gd:123 | the craft is resting (settle_j97 rest phase) | only on the ground |
| engoff.gd:148 | engines off (Ctrl held 3 s on the ground in HOVER) | only if engines were shut off and never restarted with Space |
| seat_v58.gd:368, vehsweep exit.gd:148 | an empty seat (drift) or a seat exit | only if the pilot isn't seated |

**Input:** `boost` is one action, Shift, registered with both a physical and a logical keycode (`fps/systems/input_router.gd:6,41-45`). The Drawbridge reads the same `cmd.boost` (in HOVER, its rear engines), and the laptop says the Drawbridge works. So the key does reach the game, and a keyboard or InputMap fault is unlikely.

## 3. The most likely differences (ranked; each is a guess until the laptop log arrives)
1. **The Bombard was still PARKED, or on its roll, when Shift was read.** flight_plane.gd:90 returns with boost_active false while flight_state is "parked". The Bombard sits "parked" through its whole roll (rolltakeoff), and boost there only shows through boost.gd's roll burn. If the rig read `plane_mode()` (true for a jet even when parked: it is `actor_id != "pelican"`) and "every condition", it may have read plane_mode, not flight_state. **plane_mode() true does not mean FLIGHT.**
2. **The Moth was in HOVER or on the ground, not in FLIGHT.** After a Space takeoff the Moth is in HOVER: dropmode mode "hover", plane_mode false, yet flight_state already reads "flight". In HOVER, Shift needs Space as well (this README's original finding). If Z was pressed at low speed, the Moth stalls in FLIGHT and drops. Once it is down and the pilot is out, boost is false.
3. **The rig read `boost_active` from the wrong craft.** `game.dropship` is the Drawbridge. A rig that reads `game.dropship.boost_active`, or the HUD's "controlled craft" slot, would see the Drawbridge's flag. That alone would explain "the Drawbridge works and the others don't".
4. **A different tree.** For a same-tree check, here are the sha256 prefixes of the files on this path on v3 + 895 + N1 (`logs/realpath/tree_file_shas_v3_895_N1.txt`):
   - flight_plane.gd d5b55c7b
   - boost.gd f98f276a
   - boost.json 733cba26
   - rolltakeoff.gd 2f8fd0c6
   - flyfeel.gd cafe8bd9
   - input_router.gd ed38a8dd
   - controller.gd aa0b10b7
   - nohandover.json bbe5ee44
5. **The env, if the bat differs.** `REACH_BOOST_V69` and the stallflight switches only change the push, not boost_active. `REACH_FLYFEEL*` can change the gate (see row 2 of the table above).

## 4. What the laptop should send to settle it (no fix until then)
- `git rev-parse HEAD` and `git status --short` of the tree, plus the sha256 of the 8 files above.
- The rig script, and for each Shift tick of the Bombard and the Moth:
  - which object it read (`actor_id`)
  - `flight_state`, `plane_mode()`, `dropmode_v65.mode`
  - `occupied`, `throttle`, `boost_charge`, `boost_ready`
  - `crash_state`, `in_space`
  - `Input.is_action_pressed("boost")`, `boost_active`
- Or run my probe on the laptop tree as it is: `godot --path <tree> --fixed-fps 60 --script res://tests/v70boostfighter/realpath.gd -- --actor=banshee --sp=900 --wfr=150 --wz=30` (the path that gave 239/240 here). Then send its `RP` lines.

---
# UPDATE 21:35Z: cause found. The laptop rig crashes the Bombard into CRAWL, and CRAWL turns boost off by design.

**Method:** I ran the **laptop's own rig** (`video_boost.gd`, copied unchanged except two things: `force_boost` is off, and one extra line per 15 frames, `C2X`) in the cloud at --fixed-fps 30. The extra line prints crash_state, plane_speed, real_speed, height, rolltakeoff/boost state, airdmg state, stuck_t, rotation_blocked and the flight message. File: `logs/laptoprig_in_cloud/video_boost_cloudcopy_with_C2X_lines.gd`; logs `vb_long.log`, `vb_bans.log`.

**The Bombard (longsword), measured:**
| frame (30 fps) | what happens |
|---|---|
| settle 0-60 | The rig warps it +80 m with velocity 0 and **plane_speed never set (0 m/s)**. That's a jet in FLIGHT at zero airspeed, so stall flight does what Costa's no-assist rule says: "STALL · 6 m/s · nose -8°", then nose -60° at 32 m/s, falling 78 → 43 m |
| settle 75 | it hits the ground (y 28): rotation_blocked true, plane 0, "STALL · 8 m/s · path +5°" |
| settle 90 → end | **crash_state 'crawl'**: "STUCK · CRAWL: W/S slow ahead/astern ..." (controller.gd:375-382, stuck rule). plane_speed then sits at the crawl speed (45.2 = crawl_frac 0.15 × 300) for the rest of the run |
| boost_on (W + real Shift, 75 frames) | the key is pressed, every logged gate is true, airdmg state ok, **crash_state 'crawl' → boost_active false for all 75 frames** (flight_plane.gd:132 `not crawling`) |

**The laptop's log matches:**
- The same rig, the same flight_state "flight", throttle 1.0 and charge 1.0, and the same constant speed (about 66 m/s |velocity|; the rig also writes velocity every frame).
- The craft is at y 80 at boost_on, which is real desert ground there. The cloud's stand-in ground is flat, so it came down at a different height.
- **The laptop rig doesn't print crash_state**, which is why every gate looked true.

**Why the Moth boosts with the same rig:**
- It stalls and comes down too. In the cloud it sat on the ground at y 9.5 with real speed 0 from frame 60.
- But **a craft with a HOVER mode is never put in CRAWL**: controller.gd:378, `dropmode_v65==null or stuck_crawl_hover`, part of the GROUNDHIT change of 13 Dec. So no gate stops it, and boost_active goes true.
- Side finding, logged only: while it sat stopped against the ground, its plane_speed rose 305 → 420 m/s with boost. The speed value climbs while the hull can't move. It doesn't crash anything, but it is wrong.

**So there is no Shift bug on the Bombard.** Boost is off because the staged craft has crashed into CRAWL. Flying for real at speed, the Bombard boosts 179/180 (the original README: staged **with** plane_speed at 80% of top, above its 89 m/s flying speed).

## What changes on the laptop (rig only; no game fix)
- **Rig fix:** after the warp, set `plane_speed` (and `velocity`) to a flying speed above the craft's stall speed (Bombard "flying speed 89" m/s, so use 0.8 × top), as boostprobe.gd does. Stop writing `velocity` every frame, because the flight tick owns it. Also print `crash_state` and `flight_message`.
- **realpath.gd v2**, with the three laptop fixes (`realpath_v2_laptopfixes.gd`; copy it to `tests/v70boostfighter/realpath.gd`):
  1. `possession.exit_vehicle()` out of the start Pelican, with the player put at the craft's `board_anchor`.
  2. `awaiting_release = false` after boarding.
  3. Unpause on every tick if focus loss paused the game.
- Cloud re-run of v2, Moth: 239/240 (`rp_fix_b.log`). The Bombard's real roll takeoff still can't be flown in the cloud: on the stand-in ground the roll hits something at 46 m/s. The laptop has the real runway.
- **Possible follow-up for Costa/Claude1 (not a fix here):**
  - Should Shift be refused silently in CRAWL? The HUD gives no hint.
  - The Moth's plane_speed climbs while it's stuck against the ground.
