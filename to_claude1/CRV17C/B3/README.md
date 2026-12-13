# CRV17C B3: LAN joiner fps collapse near the Warthog (n21, lan_15f)

**Verdict: the lan_15f fix in main holds. No remainder found, so no game patch. This delivery is a gauge only (test file, no game code).**

## Cause (from lan_15f, re-checked)
The joiner used to draw other players' vehicles by freezing them (`freeze_mode KINEMATIC`, `freeze = true`). A frozen VehicleBody3D has inverse mass 0 and its wheel solver divides by it. The wheel transforms go NaN and the renderer logs `Condition "!v.is_finite()"` for every wheel on every frame. lan_15f reported about 100k errors in a run, with 1 fps against 134.
The fix in main is `fps/v67/vehnet/vehnet.gd` `_kinematic()` (~line 278). It never freezes a VehicleBody3D. It uses `custom_integrator` and zeroes the velocity instead.

## Gauge: tests/v70lanhog/lanhog.gd (measured, headless Godot 4.7.2, base 8d973774 + CRV17 stack)
A stand-in Warthog (VehicleBody3D, 4 VehicleWheel3D, 1,200 kg) sits on a flat floor. The REAL `vehnet._kinematic(v, true)` makes it kinematic. It is then drawn from a snapshot every tick for 240 physics ticks.
- **Green (main as is):** 0 of 240 ticks with a non-finite wheel or body transform, and 0 renderer is_finite errors. `LANHOG RESULT PASS`.
- **Red (`-- --control=freeze`, the pre-lan_15f freeze):** 239 of 240 ticks non-finite (from tick 1), and 1,908 renderer `!v.is_finite()` errors (8 a tick: 4 wheels plus their meshes). `LANHOG RESULT FAIL FINITE`. This is the same error lan_15f saw.

Run: `godot --headless --path . --script res://tests/v70lanhog/lanhog.gd` (red: add `-- --control=freeze`).

## Remainder search
- Every `freeze = true` in fps/: `fps/v65/walker/rig.gd:309` and `:1151`, plus `fps/v67/survival/beetle_drive.gd:101` (Titan Beetle hide). These are leg walkers: `vehicle_v58._build_wheels()` runs only for `vtype == "wheeled"`, so they have no VehicleWheel3D and the wheel NaN cannot happen there. vehnet:290 freezes only bodies that are not a VehicleBody3D.
- No freeze is set through a variable, `set("freeze")` or `set_deferred`.
- vehnet writes the transform and the motion every tick (~832-853), so a drawn vehicle cannot drift between snapshots.

## Not measured here (needs the PC or laptop with a GPU)
The real fps number near a Warthog on a LAN joiner. Suggested row: the LAN pair, joiner stands within 10 m of a host-driven Warthog for 60 s. Expect 0 is_finite lines in the joiner log and fps near the 134 baseline.

## Files
B3_lanhog_gauge.patch (adds tests/v70lanhog/lanhog.gd only), gauge_on_lines.txt, red_off_lines.txt, SHA256.txt. No switch is needed because no game code changes.
