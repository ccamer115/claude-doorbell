# g19fix_08 RESULT (PC runner, 13 Dec 2026 ~21:15 ET): PARTIAL, by the 21:40 deadline

**Section 1 LANDED in `land-g19fix-3` = c40bcb40** (with g19fix_06): golden 6/6, smokes PLAY and PLAY_SAFE 0 SCRIPT ERROR, flight_tape did not move. Sections 2, 3 and 5 were not measured. Section 4 has a named cause. Built, not independently checked.

## 1. Data changes (no new switch; rollback = git)

- The package GUARD BEFORE shas matched (bfflight.json, stallflight.json, engoff.json). All three equal the package's whole files after applying.
- Lane commit 339bba75 "Crossbow: top 162, Shift 212, stalls at 40; engines off after a 2 s Ctrl hold".

Gauges (G19 PLAY.bat env, headless):

```
STALLPROBE falcon own_stall_mps 40.0  air row top 162.0 boost_x 1.306
STALLPROBE hawk own_stall_mps 50.0  air row top 180.0 boost_x 1.306
[PASS] TOP-REACH 120 s full throttle, nose 1.5 deg up: 161 m/s of the table's 162 (height +104 m)
[PASS] TOP-CAP fastest 161 m/s
STALLFLIGHT-TOPSPEED[falcon]: PASS
[PASS] TOP-REACH 120 s full throttle, nose 1.5 deg up: 202 m/s of the table's 225 (height +134 m)
STALLFLIGHT-TOPSPEED: PASS            (Drawbridge unchanged: 202 = the airbrake_v70 x0.9 top)
  ENGOFF CANCEL: PASS (Ctrl 1.00 s (half the 2.0 s hold): ring reached 0.49, engines off false, ring after release -1.00)
  ENGOFF SHUTDOWN: PASS (Ctrl held: engines off after 2.03 s (bar 1.9-2.1 s from hold_s 2.0; -1 = never))
  (REST, QUIET, DEAD, RESTART, AIR: PASS)
ENGOFF: PASS (0)
ENGOFF red --control=off: FAIL (4) RED OK
```

- **Crossbow:** top 161 of 162 (within 5 %); Shift = 162 x 1.306 = 212.
- **Crossbow stall:** 40.0 from data. Stall flight lays the falcon's reference speed so the stall lands exactly on its own `stall_mps` (stallflight.gd lines 268-272), so the stall speed is 40.0 by construction. This is a formula check (tier 2), not a flown stall.
- **Ballista** (hawk): stays 50 / 180.
- **ENGOFF gauge change:** `tests/v70engoff/ri_engoff.gd` had the 3 s hold hard-coded (CANCEL 1.5 s, SHUTDOWN bar 2.9-3.2 s). On the new data it failed (ring 0.74 at 1.5 s; off at 2.03 s).
  - It now reads `hold_s` from the data. CANCEL holds half of it, and the SHUTDOWN bar is hold_s +-0.1 s, the request's own bar.
  - The top side is tighter than the old +0.2. Nothing was widened.

## 2. Ctrl ring per craft (C12, D77, Trebuchet, Crossbow; Air Pad and sand): NOT RUN

The ENGOFF gauge covers only the Drawbridge in the G19 env, on sand: 4 feet down, ring fills, off at 2.03 s. Not run:
- the per-craft `grounded()` gear-ray counts;
- the Air Pad runs;
- the ring and "ENGINES OFF" stills.

## 3. DIAG W, Crossbow hover bob: NOT RUN (no measurement; no suspect file:line claimed)

## 4. DIAG X, Trebuchet fans don't spin: cause named (code and data read)

- **Model:** G19 flies the Trebuchet E2. `data/v66/ffx02/ffx02.json` has `ffx02_trebuchet_e2_v66` true and merge true, model `assets/v66/ffx02/trebuchet_e2/trebuchet_e2_fps.tscn`.
  - Its glb has the rotor nodes FAN_ROTOR_L0/L1/R0/R1 (plus FAN_DOOR_*, FAN_BAY_*) but no spin clip. Its clips are MODE_TO_HOVER/FLIGHT, GEAR_*, TOUCHDOWN_COMPRESSION, hatches, turret.
  - MODES.json says the rotors are driven in code: "door_open_fraction x (15 + demand x 36)" rad/s.
- **The spinning code** is `fps/v66/ffx02/bind.gd` lines 149-150 and 245-248 (`rotors = find_children("FAN_ROTOR_*")`, `rotation.y = rotor_angle`). It only runs when FFX02 attaches to the craft.
  - `loader.gd craft("vulture")` (lines 48-51) returns {} unless the row's flag `ffx02_trebuchet_fx_v66` is on.
  - That flag is **false** in ffx02.json, and G19's PLAY.bat does not set `REACH_FFX02_TREBUCHET_FX_V66`.
  - So `bind.gd` never attaches to the Trebuchet and nothing turns FAN_ROTOR_*.
  - The other path, `vehsweep/clips.gd`, has spin rows only for hawk and falcon (a ROTOR_SPIN clip), and the ffx02 clip rows for vulture have no spin row.
- **Fix options** (not done):
  - (a) turn on `ffx02_trebuchet_fx_v66` for the E2. This also brings its FFX02 propulsion FX: needs a look and a cost check.
  - (b) let `bind.gd` spin FAN_ROTOR_* without the full FX row.
- One more thing to check: `tools/ffx02/merge_static.gd` line 196 keeps "FAN_ROTOR" out of the static merge, so the merged E2 should still have separate rotor nodes. Not verified in the running scene.

## 5. DIAG Y, Tortoise (actor elephant) lifts in lockdown: NOT MEASURED; one lead from the code

- On reaching DEPLOYED, `fps/v66/elephantdeploy/arms.gd` (`_place`, lines 81-118) puts four invisible StaticBody3D "feet" on collision layer 1. Each is 2.4 x 2.2 x 2.4 m, standing on the ground, so its top is **2.2 m above the sand**.
  - They sit at the model's ARM_FOOT_* empties, or the data spots.
  - `_clear_of_hull` only steps a foot out if it overlaps the Elephant's own collider, through shape queries against the body.
- **Lead:** if the Elephant's wheels are suspension rays (not colliders), a foot under a wheel ray is not seen by that test. The suspension would then ride up onto the 2.2 m box and lift the hull.
- To prove: deploy on flat sand and log hull y and the wheel-ray contacts per tick, with `REACH_ELEPHANTARMS_V66=off` as the control.

## 6. Scores (recorded, no action)

Overall 3.5 ("definitely better than the last build"); smoothness 4; Crossbow forward speed 4 once the changes are in; enemy wreck settle looked better; his Drawbridge wreck floated. That float is wreckfloor_v70, landed as land-g19fix-2.
