# g19fix_07 RESULT (batch 6: U Sabre locked on the ground, V Bison gunner view). Fiction: a video game.

Lane `Experiments\x_rebuild_lane_load_A` detached at main `de8ecb64`, G19 PLAY.bat REACH_ env, headless, shared lock, NOGRAB, scratch settings/saves. Diagnosis only: no game code changed. One probe: `source\tests\g19diag07\probe_g19d07.gd` (log `source\logs\g19d07_probe.txt`, rc 0, 0 script errors). No timing taken.

## Flags first
1. **U is the crash system working as built, not a flight bug.** At 3 % hull a Sabre is DISABLED (small class disables at 10 %). Its first ground contact is a "touchdown". At 150-350 m/s of slide that is judged belly or hard, never fatal. From then on the craft is "down" and moves on a scripted skid: **no input is read at all**. On hard ground the skid slows at only 5 m/s², so it slides for 26-42 s and 1.7-4.5 km. If it meets a wall above 25 m/s, it blows up.
2. **The HUD speed freezes at the contact speed.** The skid never updates `real_speed`, so the readout stays on the touchdown number (Costa's "stuck at 212 m/s") while the craft is really slowing down.
3. **gscrape_v68 is not in main.** Nothing named gscrape exists in fps/, sim/ or data/ at de8ecb64. `x_j125_2026-12-06` has the folders `fps/v68/gscrape` and `tests/v68gscrape`, but both are empty. The "scrape band" rule the request names cannot be acting in G19.
4. **V: the Bison has no tankcam row**, so it falls back to bfcam's default turret sight. That puts the eye inside the Bison's TURRET mesh box, 1.6 m behind where the barrel mesh starts. The fix is one data row plus a twin-barrel centring key.
5. Measured vs from code: the touchdown table, the skid numbers and the GLB geometry are **measured** (probe). That the HUD freezes and that no input is read are **from code**. The full in-world Sabre run (3 % vs 100 %, per tick) was **not run** in the time available.

## U. Sabre at 3 % health, ~212 m/s, hugging the ground with no control until a wall

**What happens (code path):**
- Disabled line: `fps/v66/crash/airdmg.gd:65` computes `disable_frac x max`. For the Sabre, `data/v66/crash.json` classes.small has `disable_frac 0.1`, hull 420, top_mps 500. At 3 % the Sabre is DISABLED, so `deadstick.tick` flies it (`fps/vehicles/flight_model.gd:31`). FREEFALL_V68 is on.
- First contact: `fps/v66/crash/deadstick.gd:423 _ground_contact` checks the hull points against the analytic desert height. It calls `mgr.on_touchdown(judge(...))`, and at `:452` it sets `c.real_speed = vel.length()`. **That is the last time the HUD speed is written.**
- Judge: `deadstick.gd:394 outcome()` takes the worst of three columns: sink, tilt and ground share (slide / top). The live tables are crash.json touchdown belly 0.4 / hard 0.7, with freefall.json overriding belly to 12 and hard to 25 m/s of sink.
  - **Measured** (probe, tilt 5°, sink 2-12 m/s): slide 150 and 180 m/s give **belly**. Slide 212-349 m/s gives **hard** (severity 0.08 at 212, 0.99 at 349). From 351 m/s it is **fatal**.
  - So a shallow graze at 150-220 m/s is always a survivable touchdown.
- Down: `fps/v66/crash/mgr.gd:113` sets `s.state = "down"`, and `:177` adds the craft to `sliding`. From then on `flight_model.gd:38` (`if AirDmgV66.down(c): return`) returns before any input layer, so **the stick, throttle and Space do nothing**. That is "no control".
- The skid: `mgr.gd:387 _tick_skid` is scripted motion.
  - On sand (`:156`) the start speed is `slide x sand_keep 0.9`. On hard ground with sink over 3 m/s (`:157`) it is `slide x 0.85^(1/slide_x 1.3) = slide x 0.882`.
  - Deceleration (`:395`): sand `24 / 1.3 = 18.5 m/s²`, hard `6.5 / 1.3 = 5.0 m/s²`. There is **no deceleration at all while airborne after a skip** (`:391`).
  - **Measured from the live numbers:**
    - Slide 212: sand 191 m/s → stop in 10.3 s over 986 m. Hard 187 m/s → stop in **37 s over 3.5 km**.
    - Slide 240: hard **211.8 m/s** (the "212") → stop in **42 s over 4.5 km**.
- The HUD reads `seat.real_speed` (`fps/v67/hudimp/hudimp.gd:417`). `_tick_skid` never writes `real_speed` (or `plane_speed`), so **the readout stays frozen at the value from `deadstick.gd:452`**: the contact speed, including the sink.
  - Guess: Costa's 212 is that frozen 3D contact speed, or the 0.882 skid start after a ~240 m/s hard-ground touchdown. Both fit.
- The wall: `mgr.gd:420-430` (fatal test at :425). A mid-height ray meets a face (normal.y < 0.5) at over `wall_fatal_mps 25` → `AirDmg.destroy(..., "skid_into_wall")`. That is "until I hit a wall. Now I'm dead."
- **At 100 % health (from code, not run):** the craft is not disabled. A ground contact goes through `fps/actors/dropship/controller.gd:341 v58_crash_tick`, using the closing speed along the contact normal:
  - under 12 m/s: no damage;
  - 12-40 m/s: soft damage;
  - 40-160 m/s: hull damage (airbal 160);
  - over 160 m/s: destroyed.
  - `crawl_on_hit 0` (data/v58/craft.json), so the craft keeps flying with a live stick. A shallow graze has a small normal closing speed, so at 100 % it is a damaging scrape you can fly out of. At 3 % the same graze is a touchdown with no control.
- "Which rule holds the craft at a fixed speed": no rule holds it fixed. It is the 5 m/s² hard-ground skid deceleration (0 while skipping), plus the frozen HUD number. The input is ignored by `flight_model.gd:38` (down state).

**Suggested fix (each behind its own switch, for Costa to pick; nothing built):**
- `skidspeed_v70`: `_tick_skid` writes `c.real_speed` (and `plane_speed`) from the real move each tick, so the HUD shows the slide slowing down. This is pure honesty, with no feel change.
- `grazeair_v70` (**design call for Costa**: "scrapes recoverable" vs "disabled = dead stick"): a DISABLED craft whose contact is a graze (sink under the belly sink, ground share under the belly line, the hull leaving the ground next tick) takes hull damage like the 100 % rule and stays in the dead-stick glide, instead of locking into a skid. Only a contact that stays on the ground becomes the touchdown.
- `skiddecel_v70`: a hard-ground skid deceleration for small craft that ends a 200 m/s slide in roughly the 150-250 m Costa ruled on 27 Nov (`_skid_doc_v2`: "hard ~150-250 m"). Today's 6.5 / 1.3 gives 3.5-4.5 km, more than 10x his number. This is a data change in crash.json (`slide_decel_hard_mps2` or the small class `slide_x`). Speed should also bleed during skips.
- Optional: let the pilot climb out (E) during a slow skid. Not ruled.

## V. Bison gunner looks through the back of the gun

**Two rules (code):**
- **Bull (scorpion):** `data/v67/tankcam.json` rows has `scorpion` only (up_m 3.6, rest_pitch_deg 4, arm_m 14, barrel_along 0.35, barrel_up_m 0.45, fp_fov 70). In `fps/v67/tankcam/tankcam.gd:67 owns()`, a vehicle with no row returns false. With a row, V goes to `barrel()` (`:131`): the eye sits on the bore line, 0.35 of the way from the barrel pivot to MUZZLE and 0.45 m above it, in the barrel's frame, so it rises and dips with the gun. The gun and hull stay drawn. Near plane 0.05.
- **Bison (grizzly = Bison, names_v1.json):** there is no tankcam row, so `camera_director.gd:92` falls through to `BFCamV66.turret_fp` (`fps/v66/bfflight/cam.gd:88`). There is no `grizzly` row in data/v66/bfflight.json cam rows, so it uses the default `fp_eye [0, 1.2, 0.4]` in the TURRET frame (+12° pitch, fov 75, near 0.1, the gun and hull drawn: `_show_craft`).
- Both Bison seats get this view: the driver (main gun `seat: driver`) and the package gunner (`vehicle_v58.gd:626 _gunner_v65`, which makes `turret_seat` true).

**Measured (GLB geometry, M850_Grizzly_R5.glb vs Scorpion_R5.glb, model frame):**

| | Bull (Scorpion_R5) | Bison (M850_Grizzly_R5) |
|---|---|---|
| TURRET origin | (0, 2.42, -2.11) | (0, 2.58, -1.32) |
| BARREL origin | (0, 3.40, -1.28) | (0, 3.53, 1.13) |
| Muzzles | MUZZLE (0, 3.54, 4.51) | **two**: MUZZLE (+0.49, 3.59, 6.11) and MUZZLE_2 (-0.49, 3.59, 6.11) |
| Eye Costa sees today | tankcam rule: (0, 3.99, 0.74), above the RECOIL tube | bfcam default: **(0, 3.78, -0.92)** |
| Bison eye vs its meshes | | **inside the TURRET mesh box** (z -5.12..2.14, y 2.41..5.65); 1.64 m behind the start of the BARREL mesh (z 0.72) and 2.8 m behind the RECOIL tubes (z 1.86) |

That is the "looking through the back of the gun". The check uses bounding boxes, so "inside" means inside the housing's box; a still was not taken.
- Applying the Bull's rule unchanged to the Bison gives an eye at (0.49, 4.04, 2.87). That is on the **right** barrel's bore (tankcam uses `muzzle_nodes[0]`), 0.13 m above RECOIL_1's box top (3.91), and outside every gun mesh. So it works, but it is off centre by 0.49 m because the Bison has twin guns.

**Suggested fix:** switch `tankcambison_v70` (env REACH_TANKCAMBISON_V70):
- Add a `grizzly` row to `data/v67/tankcam.json` rows. Start from the Bull's numbers: barrel_along 0.35, barrel_up_m 0.45, up_m ~4.0 (the turret box top is 5.65; check the third-person pivot clears the CUPOLA), arm_m ~16 (the hull is 12.4 m long), rest_pitch_deg 4, fp_fov 70.
- Add one new optional key, `bore_x_mid: true`. When the row has two muzzles, `barrel()` takes the eye's x as the mean of MUZZLE and MUZZLE_2, so the view sits between the guns. Today `tankcam.gd:142-143` reads muzzle 0 only.
- With the switch off the row is ignored, which equals G19.
- elevup already lists grizzly (+22°), and `barrel()` uses `ElevUpV68.cam_top`, so the pitch limits carry over.
- Gauge: the eye is outside every TURRET/BARREL/RECOIL mesh box, with a red control of the default bfcam eye (it must fail: inside TURRET, measured above).
