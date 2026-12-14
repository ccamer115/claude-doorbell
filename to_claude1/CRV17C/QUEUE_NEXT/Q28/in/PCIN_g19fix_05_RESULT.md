# g19fix_05 RESULT: Costa's G19 notes, batch 4 (L to R). DIAGNOSIS ONLY

Fiction: a video game. No game code changed. No commits. Lane `Experiments\x_rebuild_lane_load_A` (detached at main `de8ecb64`), probes in
`source\tests\g19diag05\` (test code only: `death_audio.gd` windowed with the Dummy audio driver; `tortoise.gd`, `hawkmoth.gd` and `hawkmoth_w.gd` headless).
Runs used the G19 PLAY.bat REACH_ env, REACH_NOGRAB=1, scratch settings and saves, the shared lock, rowdog 900 s. Logs: `source\logs\g19d05_*.txt`.
Timing: none taken. PC was CONTENDED (other agents' Godot runs).

**STATUS: COMPLETE for the time box (21:04 ET). Stills for N, Q and R were not taken (window time went to the L audio runs).**

## Flags first

1. **M (base guns at full volume far away): cause found.** Every base gun shot plays through `combat.play_sound("shot")`. That is a **2D AudioStreamPlayer at a fixed -18 dB**, with no position and no distance attenuation, so it is the same loudness at 5 m or 5 km.
2. **N (Tortoise): measured.**
   - (a) Both seats work the main gun: `driver_fires = true` and `gunner_v65 = true`.
   - (b) The gunner's default view (first person by default) puts the camera **inside both the TURRET and BARREL mesh boxes** (`cam_inside=true`), 0.21 m above the barrel pivot.
   - (c) The model has **no Deploy clip**: the Elephant R5d AnimationPlayer holds only `["Scene"]`. Nothing visible can move, whatever the state does.
3. **O (Hawkmoth): reproduced. It hops 8 m, stalls nose-down, the nose sticks in the sand (pitch-up refused, `rotation_blocked`), and the throttle then "hits" it every 0.5 s at the asked-for speed (12 to 39 m/s, real speed 1 m/s) until it is disabled.** In detail: the craft cannot fly off the pad as built. The Hawkmoth is `gigas`, a fixed-wing bomber: no HOVER mode, and not in rolltakeoff's `wheeled` list. Space lifts it straight up 8 m at 3 m/s. Then flight takes over at **0 forward speed**, so it stalls at once ("STALL 2-5 m/s, path -78°") and drops. W (throttle) does nothing while it sits parked. Measured on the pad.
4. **P ("hull on the pad")**: the pad check names an unnamed collider by its node name. The grey Bastion's body node is literally named `HULL`, so a delivered Bastion reads "No free pad: a HULL on pad A-X1". From code; the Bastion buy does not compile in this lane (flag 7).
5. **Q (Moth engine FX)**: the Moth is not on the approved FFX-02 path at all. It draws the old generic crossed-card plume: **12 m x 2.2 m per engine on a 5.07 m craft, additive, gain 1.15, the UNSC engine texture**. Boost makes it 2.6x, about 31 m.
6. **R (storm reads as a flat plane that follows the camera)**: confirmed in code. The dust sheets are three quads locked to the camera at 12, 35 and 90 m; they take the camera's full basis, roll included. The storm wall is placed relative to the camera's position too.
7. **Lane caveat:** this lane is missing `assets/v69/drbc12/drbc12_skin_onepane.scn`, and its class cache lacks `MammothGreybox`, so `factory_mammoth.gd` fails to compile here. G19's exported build has both. Everything else loaded.

---

## L. Rapid repeating sound on death

**Measured so far (on foot, desert survival, no waves, windowed, every audio voice start logged for 10 s after the death):** only one landing step and one gear creak play, at t=0.02 s. Nothing repeats. So a plain death with no enemies near and no craft does not loop a sound. The repeat needs something that only exists in a real fight or a craft death. Craft-death run: see "L, craft" below.

The code paths that CAN repeat after a death:
- **L1, enemy rounds on the dead body (likeliest on foot, from code):** `fps/merge02/director.gd:615-617`. A round that hits `game.player` calls `FeelBusF1.player_hit` before anything checks health. That reaches `fps/v64/feel/feel_director.gd:464-487 on_player_hit`, which plays `snd_player_shield_hit` (line 487) and the HUD hit **for every round**, alive or dead. `vitals.damage` (fps/systems/vitals.gd:9) refuses a dead player, but the sound has already played. The AI stops aiming at a dead player (`director.gd:68` needs `health > 0`), but bolts already in flight, splash and auto-fire bursts still land for about a second. During the death cam the body stays where it fell.
- **L2, the shield-empty alarm:** `fps/v64/vitals/vitals.gd:101-120 _tick_alarm` repeats `snd_shield_down` every 2.299 s while `p_shield <= 0` and no recharge runs. It does not check whether the player is dead, so it keeps going through the whole death cam (4 s, deathcam_v66).
- **L3, the craft "suspension" thump (craft death):** `fps/systems/audio.gd:251-253`. For every craft in `game.vehicles`, `if v.impact > 3.5 and suspension_wait <= 0: play_world("suspension", ...)`, re-armed every 0.3 s. `impact` is the craft's velocity change per tick (`flight_plane.gd:225`, `flight_hover.gd:112`, `heli2.gd:147`). A craft scraping or tumbling (velocity change over 3.5 m/s a tick) thumps 3.3 times a second.

**Suggested fix (Claude 2 job), switch `deathsnd_v70`:**
- (1) In `feel_director.gd on_player_hit`, return early with no sound or HUD hit when `vitals.health <= 0` or `deathcam.running(game)`.
- (2) In `vitals.gd _tick_alarm`, treat a dead player as "not down": no repeat while `health <= 0`, and reset `_was_down` on respawn.
- (3) In `audio.gd tick`, skip the suspension thump for a craft that is destroyed, wrecked or hidden (`cr66` state not "ok", or not `visible`), and for the player's craft while `crash_state == "crawl"`.

Which of L1, L2 or L3 Costa heard: see the craft run below. If L3 does not show, it is L1 or L2 (both from code).

## M. Base guns heard at full volume far away

- **What plays the shot:** `fps/v67/s4g/autoturret.gd:313-314` (s4g base turrets, rate_hz 1.5 / 6 / 6 in `data/v67/s4g.json:119,150,180`) and `fps/v68/fortturret/fortturret.gd:604-605` (fort turrets, rate_hz 5.0 / 1.25 in `data/v68/fortturret.json:50,65`). Both call `combat.play_sound("shot")`.
- **Why it is not attenuated:** `fps/systems/combat.gd:84-89` builds the voices as `AudioStreamPlayer` (2D, bus "Effects"). `combat.gd:678-685 play_sound` sets `volume_db = -18` (−10 for "nuke") and calls `play()`. There is no position, no unit_size, no max_distance. The listener gets −18 dB at any range. A 6 Hz turret is heard at the same level from a Moth 2-5 km out.
- For contrast, the player's own guns use `audio.play_gun` (3D, unit_size 8, max_distance 140; `fps/systems/audio.gd:65-91`), and world sounds use `play_world` (3D, unit 5, max 100).
- Measured: no (the windowed audio probe ran with no waves, so no turret fired). From code; unambiguous.
- **Suggested fix, switch `basegunsnd_v70`:** autoturret and fortturret call `game.audio.play_gun(<id>, muzzle_origin, level)` or `play_world("shot", muzzle, level)`, a 3D voice at the muzzle. Give it a far-gun range: a far voice with unit_size around 20-30 and max_distance around 1500-2500 m, or a distant-report layer. Keep `combat.play_sound` for the player's own and cockpit sounds only. Off = today.

## N. Tortoise (the `elephant` actor) gun and deploy

Model in G19: `assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/M313_Elephant_R5d.glb` (`data/v65/vehicles/elephant.json:10-11`). R6b is not bound.

- **(a) Can the DRIVER fire? Yes.**
  - Data: `data/v65/vehicles/elephant.json:367`, `weapons[0].seat = "driver"`.
  - Code: `fps/v58/vehicle_v58.gd:601`. The gun ticks when `(role == "driver" and BFSeatsV66.driver_fires(self)) or _gunner_v65()`.
  - `driver_fires` (`fps/v66/bfflight/seats.gd:51-55`) is true unless the package id is in `gunner_only`, which is `["shadow"]` only (`data/v66/bfflight.json` values.seats.gunner_only).
  - `_gunner_v65()` (`vehicle_v58.gd:626-627`) is true for the gunner seat, because the row has `pkg_v65`.
  - Measured: `driver_fires true`, `gunner_v65 true`. So both the driver and the gunner aim and fire the one M41 gun.
  - Fix if Costa wants the driver to only drive: add `"elephant"` to `gunner_only`, behind switch `tortgunner_v70` (the Shadow rule, Rule 10: data, not code).
- **(b) Gunner camera inside the gun: measured.**
  - The bfflight cam row for the elephant (`data/v66/bfflight.json` values.cam.rows.elephant) has `fp_default: true` and `fp_eye: [0, 1.4, 0.5]` (turret-local).
  - `fps/v66/bfflight/cam.gd:88-110 turret_fp` puts the eye at `turret_node.global_transform * fp_eye`.
  - Measured on boarding the gunner seat: camera in turret frame (0.00, 1.40, 0.50), in barrel frame (0.00, **0.21**, −0.03). `cam_inside = true` for the TURRET box (y 86.01..87.48) and the BARREL box (y 86.81..87.43) at camera y 87.43.
  - Line 101 of cam.gd: `_show_craft()` keeps the hull and gun drawn ("the sight sits above the turret roof"), but on this model it does not sit above: it is inside the barrel.
  - After V: the third-person camera sits 19 m behind and 8.7 m up, outside the gun (fine).
  - The SEAT_GUNNER node itself is at turret-local (0, 0.76, −0.15), also inside the turret.
  - The Bull's rule (tankcam_v67, `data/v67/tankcam.json` rows.scorpion) is a chase on the gun's aim line, with V = an eye on the bore line `barrel_along 0.35`, `barrel_up_m 0.45` above it. It has no elephant row.
  - **Fix, switch `tortcam_v70`:** either (1) raise the elephant `fp_eye` to clear the TURRET box top (y 87.48 world = turret-local about 1.45) plus margin. For example `[0, 2.0, -0.6]`, above and behind the barrel pivot; verify against the boxes above. Or (2) add an `elephant` row to `data/v67/tankcam.json` (the Bull's camera; `tankcam.owns` already accepts driver-fires or package gunner) and drop `fp_default`. Option (2) is the same fix g19fix_07 V asks for the Bison.
- **(c) Deploy:**
  - Switch `elephantdeploy_v66` is ON in G19 (PLAY.bat:74). Key: `dropmode_v65` (Z). The state machine is `fps/v66/elephantdeploy/deploy.gd:110-131 toggle`, which only works for the player in the DRIVER seat (`_player_driver`, deploy.gd:60-64).
  - The clip it plays is `"clip": "Deploy"` (`data/v66/elephantdeploy.json`), looked up at deploy.gd:33-44. **The R5d model has no such clip.** Measured: AnimationPlayer clips `["Scene"]`, so `ap = null` and `_pose` (deploy.gd:78-87) moves nothing.
  - The data file's own doc says so: "R5d/R6b have none yet: nothing is drawn moving until the model lane adds it".
  - The "arms" (`elephantarms_v66`, ON) are four invisible StaticBody feet that exist only while DEPLOYED (`fps/v66/elephantdeploy/arms.gd:1-4`): collision only, nothing drawn. The AA turret has no model part either.
  - Does the state change? First run invalid (my probe sat the player in the gunner seat: possession picks the nearest seat). Driver-seat rerun: see "N, rerun" below.
  - **Fix:** art. It needs a model with a Deploy clip (arms, feet, AA turret), an Astra brief. Code side nothing; maybe a HUD line "DEPLOYED (no deploy animation yet)", switch `tortdeployhint_v70`. Gap row exists in spirit (J-90, R6_NOTES).
- Stills: not taken (headless runs only).

## O. Hawkmoth bomber stuck on terrain, won't rise on Space, blows up

The Hawkmoth is actor `gigas` (`data/v67/s4g.json:723-740`, pad_class air_l). In `data/v66/craftw1/craft.json:159-165`: `"hover": false`, `"role": "bomber"`, `numbers_from: "longsword"`. It is not in rolltakeoff's `wheeled` list (`data/v69/rolltakeoff.json`: sabre and longsword only). It gets no dropmode (HOVER/FLIGHT), so it takes the OLD plane takeoff in `fps/vehicles/flight_plane.gd:54-61`.

**Measured (requisitioned through `req.request` onto pad A-L1, desert, headless):**
- t=0-2 s: parked, all 4 gear rays on the pad, hull 1200.
- Space at 2 s: `takeoff`. It rises straight up at 3.0 m/s (`takeoffRise`), throttle set to 0.35, until about 8 m over the ground (`takeoffClearance`).
- t=5.7 s: hand-over to `flight` at **forward speed 0**. Message "STALL · 2 m/s · nose -3° path -78°", then "STALL · 5 m/s · nose -13°". It falls nose-down.
- A second Space at 6 s turned it into a supported `landing`, and it re-parked at 9.9 s. W held 10-16 s while parked did nothing (`flight_plane.gd:85-94`: parked = throttle 0, speed 0, velocity 0, return).

So the Hawkmoth cannot make flying speed from a standstill. Space gives an 8 m hop, then a stall drop. The engine at 0.35 throttle on a heavy bomber cannot reach stall speed in an 8 m fall. When it lands hard or skids, the crash rules take over. Costa's "stuck on terrain, won't rise on Space, blows up" is the next step of this loop:
- Once in `flight` on the ground, `flight_plane.gd:54` (`parked and contact_count < 4 -> flight`) and the flight branch apply.
- Space in flight is a landing request: "No landing support" when the ground under it is not flat (lines 64-67).
- The ground contact goes to `controller.gd v58_crash_tick` (scrape/crash, `crawl_on_hit`, `stuck_crawl` at controller.gd:372-382), where contact damage builds up until it blows up.

W-variant run (Space, then W held from the hand-over; Space again at 10 s and 15 s) and the flat-sand run: see "O, W and sand" below. They give the per-tick damage cause.

**Suggested fix (needs Costa's word: it touches the no-assists rule):** pick one, under switch `hawkmothtakeoff_v70`.
- (1) Add `gigas` to rolltakeoff `wheeled` (roll on wheels, wings lift at speed; `data/v69/rolltakeoff.json`). The air_l pad is only 48 m, so it needs a runway or the desert.
- (2) Give it a HOVER/FLIGHT dropmode like the Trebuchet (Covenant craft hover in the art language).
- (3) Spawn bought fixed-wing craft airborne, per Costa's own P rule (1 km up, above stall speed).
- Option (3) fits Costa's P ruling directly.

## P. Buy pad blocked by a hull

- **Which check refuses:** `fps/v58/req/req.gd:476-478` (seat vehicles) or `fps/v70/buy/walkin.gd:35-37` (the Bastion) calls `find_pad`, `req.gd:553-572`. Each pad of the class goes to `blocker()`, `req.gd:581-608`:
  - (1) a footprint test against `game.vehicles` (req.gd:590);
  - (2) a box overlap of the pad, mask `1|2|4|16|32` (req.gd:599-608).
  The first collider found is named by `_name_of`, `req.gd:632-645`. A node that is not a vehicle, a soldier or a team member falls through to **`"a %s" % node.name`** (req.gd:645). The message becomes "No free pad: a <name> on pad <id>" (req.gd:571, 478).
- **"hull":** the only physics body in the code named HULL is the grey Bastion's root `AnimatableBody3D`: `fps/v68/mammoth/mammoth_greybox.gd:85-93`, `names = ["HULL"] + ...; b.name = nm`. Its outer collision set sits on the walk and Vehicles layers (mammoth_greybox.gd:250-259). It is not in `game.vehicles`, so only the overlap test sees it. Its name comes out as "a HULL".
  - The Bastion's pad class is `air_xl` (`data/v58/req.json:116-126`: "Its 86 m hull fits only the Air Pad's air_xl pad (110 x 80 m)"). There is exactly one air_xl pad, A-X1 at (95, −265) (`data/v67/s4g.json` pads).
  - So once a Bastion is delivered, the Leech (air_xl) and a second Bastion are refused: "No free pad: a HULL on pad A-X1".
  - A parked craft whose collision child is unnamed gives the same kind of message.
  - Measured: no. The Bastion factory does not compile in this lane (flag 7). From code; it fits the message exactly.
- **Costa's rule for the Claude 2 job, switch `padfallback_v70`:** when `find_pad` returns no pad (req.gd:477 and walkin.gd:36), do not refuse.
  - **Ground vehicles:** search outward from the nearest pad of the class for the nearest free spot (reuse `blocker()` with a synthetic pad dictionary: pos, yaw, size = the class size). Use a ring or spiral of candidates every ~half a vehicle length out to ~150 m, ground height from `survpad.pad_y` / the terrain.
  - **Flying vehicles:** make the craft 1000 m above the pad, nose level, heading along the pad yaw. Set velocity = forward × (stall speed × 1.2 or more), with flight_state "flight", landed false and gear up. A dropship or hover craft goes in FLIGHT mode (`dropmode_v65.set_mode(c, "flight", ...)`), above its stall speed. Seat the player as today (req.gd:500-510).
  - Also make `_name_of` read better: name the Bastion ("the Bastion"), e.g. by giving MammothGreybox a `display_name` or meta.

## Q. Moth engine FX too strong (no change made)

- The Moth is `banshee` (`data/v67/s4g.json:667-680`). Its engines are NOT drawn by the approved FFX-02 drivers: `fps/systems/effects.gd:404-406` skips only crafts that `ffx02/bind.gd owns()`. The Trebuchet (vulture) draws its own engines (`vulengines_v66`, line 408). The Drawbridge draws FFX-02's nozzle (`engfx_v68`, ON in PLAY.bat:189).
- The Moth falls to the **generic crossed plume** (two crossed additive cards):
  - Texture `unsc_engine` for every craft except `seraph` (effects.gd:126, so a Covenant craft wears the UNSC engine card).
  - Size: `length_m 12.0`, `width_m 2.2` (effects.gd:524-526), scaled by burn.
  - Burn: `0.2 + 0.8 × speed/maximum` flying, 1.6 boosted (effects.gd:414). `boostfx_v70` raises boost to 2.6 at 24/s (`fps/v70/c2b/boostfx.gd:12-13,24`).
  - Material: unshaded, `blend_add`, `depth_draw_never`, alpha 0.85 (effects.gd:208), shader gain 1.15 (effects.gd:532).
  - Sockets: `data/v59/banshee.json` engine_sockets (±2.83, 0.894, 1.86). Craft length 5.07 m, width 5.66 m.
- Numbers: at top speed each plume is 12 m x 2.2 m, **2.4 times the Moth's own length**, two of them. Boosted: 31 m x 5.7 m. In hover or slow flight: 2.4 m minimum (burn 0.2).
- By contrast, the Hawk's fill torch is 0.9-1.8 m core/sheath (`fps/v66/vehsweep/torch.gd` header). The approved FFX-02 look on the Drawbridge/Trebuchet is a nozzle-axis plume sized by the art (`data/v66/ffx02/ffx02.json`).
- Stills at 15 / 40 m: **not taken**. No windowed time was left for a flight rig; the windowed slot went to item L.
- **Suggested fix, switch `mothfx_v70`:** give the banshee its own row instead of the generic default. Plume length about 2.5-3.5 m and width about 0.6-0.8 m (scale by craft length), the `cov_engine` texture (as seraph), and boost at most 1.6. Better: bind an FFX-02-style nozzle driver for the banshee (Astra art; gap row) and add it to the effects.gd skip list.

## R. Storm reads as a flat plane that moves with the camera (no change made)

What draws the storm: `fps/v66/desert/storm/storm_view.gd` (DESSTORM, driven by `stormrun_v67` in survival):
- **Fog:** the plain exponential fog density from `Storm.sight_m` (storm_view.gd:376-378, 568-571, 587-591). A screen-wide effect. On the Compatibility renderer there is no volumetric fog (header lines 2-5).
- **Dust "sheets": the flat planes.** `_build_sheets` (storm_view.gd:238-256) makes 3 `QuadMesh` (1 on laptop quality) at distances 12, 35, 90 m. Every frame (storm_view.gd:418-428) each is placed at `cam_pos + cam_forward × d` with **`basis = cam.global_transform.basis`**, scaled to fill the view. So it is glued to the camera in position AND rotation, roll included. Rolling or turning, the sheet turns with you, and you never fly into or past it. That is "a flat plane that moves with the camera". Only the shader's noise is sampled at world points (`ground_y`, `drift`), so the texture slides while the card stays fixed to the screen.
- **The wall:** one curved strip (`_build_wall`, storm_view.gd:199-236), placed each frame at `apex = cam_xz − wind × wall_dist(depth)`, `apex.y = cam.y − 60` (storm_view.gd:388-395). Its position is relative to the camera, so its distance only changes with the storm's depth/time, never with where you fly. Flying toward it never gets you closer.
- Lightning bolt and omni light: world-placed at the strike point (storm_view.gd:479-497). Fine.
- Stills from 4 headings and rolling: **not taken** (window time used for L).
- **Suggested fix, switch `stormworld_v70` (look, Costa's call):**
  - (1) Sheets: drop the roll (basis from camera yaw only, world up). Better: replace the camera-locked cards with world-anchored dust volumes, e.g. a ring of large world-space billboards or slabs on a grid around the camera that you fly through and past (recycled by distance), each yaw-facing only.
  - (2) Wall: anchor `apex` to a world front line from the sim storm (`sim/v66/desert/storm.gd`: the front position along the wind at time t), not to the camera, so approaching it closes the distance.

---

## L, craft (measured)
Sabre parked on sand at (70, -125), player seated, `AirDmg.destroy`. Every voice start logged for 10 s: **one** `snd04_missile_detonation_light_B.wav` at t=0.11 s (3D, unit 10, max 160). Nothing repeats.

So neither probe death repeats a sound. The repeat Costa heard needs live enemies (L1 or L2), or a craft still sliding (L3). Probe gap: no waves were running, so L1 and L2 could not be exercised. Both are from code, and both fit "rapid" only loosely: L1 repeats at the enemy fire rate, L2 every 2.3 s, L3 every 0.3 s.

Also seen in both runs, unexplained: 10 s after the death, health was still 0 and no respawn had happened, although the death cam is 4 s. `deathcam.gd:162-165` counts down only while `game.paused` is false. This may be a probe artifact (the probe called the death door during the start-up release). Not chased.

## N, rerun (measured, player in the DRIVER seat)
- `role driver`, `driver_fires true`: the driver aims and fires the M41.
- The driver's default camera is the same `fp_eye` sight: camera inside the TURRET and BARREL boxes (barrel frame 0.00, 0.21, −0.03). `turret_seat()` (cam.gd:41-47) counts the firing driver as a turret seat.
- Deploy: Z is bound (`dropmode_v65` = Z). The real Z tap gave `stowed -> deploying (t 0.5 s, pos 0.11) -> deployed (pos 1.00 by 7 s)`, with toggles 1 and refusals 0. **The state changes and the drive is held, but `ap = false` (no clip), so nothing on the model moves.** Costa sees "nothing happens" apart from the vehicle not driving.

## O, W variant (measured): this is Costa's "stuck, won't rise, blows up"
Pad A-L1. Space at 2 s, W held from 5.5 s (the takeoff hand-over), Space again at 10 s and 15 s:
- 5.8 s: flight, STALL 3 m/s, 7.3 m up.
- 6.6 s: throttle 0.95, speed 1.6 m/s, **stopped in mid-air at 5.2 m over the ground with 0 gear contacts**.
- 7.6 / 8.6 / 9.6 s: `HIT at 16 / 25 / 34 m/s`, hull 1200 -> 1171 -> 1027 -> 767. Real speed about 1 m/s, `crash_state crawl`.
- 10.6 s: Space = supported landing; it re-parks with hull 594.
- 15.6 s: Space = takeoff again; at 18.6 s flight at 9 m/s, 1.7 m up.
- 19.6 s: `BELLY-IN`, AirDmg `down`, hull 213; the pilot is thrown out (occ false).

**The number that explains it:** the "HIT" closing speed equals the speed the throttle is asking for, re-hit every 0.5 s (`crash_cd`). The craft is held against something it cannot see past.
- `flight_plane.gd:208-215`: closing = −old_velocity·normal for each slide contact.
- `controller.gd:349-371`: a hit at least 3 m/s every 0.5 s. With `damage_from_mps 12`, `soft_share 0.25` and `crawl_below_mps 40` (`data/v58/craft.json:6-15`), each hit takes up to 25 % of the hull. `crawl_on_hit 0` (GROUNDHIT, 13 Dec) gives the "HIT at" message.
- So the bomber, wedged in mid-air, takes a soft hit every half second, harder as throttle builds, until it is disabled.
- What it is wedged on: see "O, contacts" just below (measured).

## O, contacts (measured, probe `hawkmoth_c.gd`, same inputs)
- t 6.3-10.0 s, every sample: the only contact is `GroundFeelerV67` (the big-craft ground feeler, `fps/v67/bombardlag2/bombardlag2.gd:83`, bombardlag2_v67 ON in PLAY.bat:162; the Hawkmoth's 35 x 41 m footprint is over its 1000 m² threshold). It sits on the desert ground tile `DesTile_47_45`, normal (0, 1, 0), at (80.6, 45.6, -196.0). That is **21 m ahead of the craft's centre (z -175): the nose, on the sand**.
- Gear heights confirm the pitch: front gear foot 47.64 m, rear gear foot 54.09 m, over ground at 45.65. **The tail is 6.4 m higher than the nose.** The stall after the hop pitched it nose-down, and the nose dug in while the centre stayed 5.2 m up.
- `rotation_blocked = true` on every one of those samples. The pitch-up the player asks for is refused: `controller.gd:435-450 pitch_safe` steps the pose and refuses when `pose_clear` fails, which it does with the nose in the ground. So W pushes the nose into the sand and the stick cannot lift it.
- Each push is a "HIT": 12, 16, 21, 25, 30, 34, 39 m/s, every 0.5 s. The closing speed is `−old_velocity·normal` (`flight_plane.gd:208-215`), where **old_velocity is the commanded velocity before the slide**, not the real speed. The craft's real speed was 0.99 m/s the whole time. Hull 1200 -> 594 in 3 s, then belly-in and disabled.
- **Cause (two parts):**
  - (1) The old Space hop hands a fixed-wing bomber to `flight` at 0 forward speed 8 m up (flight_plane.gd:56-61, 156-160). It stalls nose-down into the sand.
  - (2) Once the nose is on the ground, the closing speed is measured from the asked-for velocity, so a craft that is not moving takes "hits" that grow with the throttle, until it dies.
- **Fix suggestions:**
  - `hawkmothtakeoff_v70`: the takeoff fix above, preferably Costa's P rule: bought fixed-wing craft start airborne above stall speed.
  - `hitreal_v70`: closing from the craft's real motion (`real_speed` / the previous tick's actual velocity along the normal), not the commanded velocity, so a parked or wedged craft is not hit by its own throttle. Rule check: "nothing is immune" still holds, because real impacts still hurt.
  - Optional: let pitch-up through `pitch_safe` when it reduces the penetration.

Flat-sand comparison: **not valid.** The seat door refused the player on the sand spawn (`sand seated false`), so the craft just parked.

## Run status
All runs finished:
- `g19d05_dthfoot` and `g19d05_dthcraft`: windowed, Dummy audio.
- `g19d05_tort2` (gunner seat) and `g19d05_tort3` (driver seat).
- `g19d05_hmpad`, `g19d05_hmw`, `g19d05_hmc`: Hawkmoth on the pad.
- `g19d05_hmsand`: invalid, the seat door refused the player.

Every run hit the same compile error, in `factory_mammoth.gd` (flag 7). It is boot noise; the probes ran past it.

**What is measured vs from code:**
- Measured: L (no repeat with no enemies), N (a, b, c), O.
- From code: M, P, Q, R, and the L candidates L1-L3.
