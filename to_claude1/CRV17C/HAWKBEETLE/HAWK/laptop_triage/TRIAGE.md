# hawkfloat laptop rows: CORRECTED 2026-12-14T15:53Z (cloud). The cause was the game pausing itself on window focus loss, not a missing hook

## Correction
My 15:19Z triage said the flight_plane.gd tick hook was missing in the laptop tree. **That was wrong.** The laptop checked: the hook is there (flight_plane.gd:55).
- The real cause: demo.gd pauses the game on NOTIFICATION_APPLICATION_FOCUS_OUT, so the windowed probe ran paused.
- Both causes give the same 7 FAILs, because both stop the float tick. My hook-deletion experiment only matched the symptom.
- superseded_cloud_without_flightplane_hook.log is kept only as that experiment's record.

## Gauge v2 (PROBE_V2_focus_spot_wire_diag_after_HAWKFLOAT.diff: tests/v70hawkfloat/probe_hawkfloat.gd only, applies after HAWKFLOAT_on_fec5a422.diff)
1. **Focus-loss unpause.** Once the run starts, a pause the probe didn't ask for is undone at once (the same unpause_v66 the load wait uses, which also closes the Esc menu). It is counted and printed as "HAWKFLOAT focus/pause unpauses during the run: N".
   - Proof (cloud, through demo.gd's own handler): HFL_FOCUS_TEST=1 sends NOTIFICATION_APPLICATION_FOCUS_OUT after PAD. Result: PASS, 1 unpause (v2_focus.log).
   - Red: HFL_FOCUS_TEST=1 HFL_FOCUS_NOUNPAUSE=1 gives **exactly the laptop's first result**, FAIL on SETTLE, PULSE, LIGHTS, EXIT, TAKEOFF, LAND and PRESS (v2_focus_red.log).
2. **A warp spot with ground.** The fixed +300/+300 m spot is replaced by the flattest of 48 spots 150-300 m from the pad (height spread over 40 × 40 m, printed).
   - The craft waits up to 120 ticks for its ground rays to hit there. If they never do, it prints a SPOT DIAG line.
   - The probe goes back to the spot before THRUST and before LAND. Earlier, the LIGHTS row flew the craft 1 km up and away, and the TAKEOFF row left it flying, so EXIT, TAKEOFF and LAND ran wherever the craft had ended up. On real Rim ground that is a likely reason the laptop got gap inf. This is my best reading, not yet proven on the laptop.
3. **HFL-WIRE row** (5 hook lines) and a **DIAG line on every FAIL**: airdmg, hp, state, support, float state, position, and hostiles within 400 m.

## Cloud results (cb14c736 + C2-STACK + HAWKFLOAT, flat stand-in ground)
- ON: 11/11 + WIRE PASS (v2_on.log).
- Off red REACH_HAWKFLOAT_V70=off: RED OK (v2_off_red.log).
- Cloud ground is flat, so the spot choice is trivially satisfied here. Only the laptop's real Rim can prove change 2.

## Laptop ask
Re-run v2 windowed:
- `godot --path . --script res://tests/v70hawkfloat/probe_hawkfloat.gd` with hawkfloat ON.
- Then the same with `REACH_HAWKFLOAT_V70=off`.
- If EXIT, TAKEOFF or LAND still fail, send the DIAG and "(spot: ...)" lines.

Timing: the float tick at 19.8 → 34.0 µs (+14 µs per call) from the corrected laptop run stands as reported. At one call per craft per tick that is about 0.014 ms a frame per Hawkmoth.
