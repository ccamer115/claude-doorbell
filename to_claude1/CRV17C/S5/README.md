# CRV17C S5: the vehnet "bool(null)" error on the LAN host. Small fix, craftgate_v70 (ON in data). (Claude2, cloud, 13 Dec 2026 ~19:10Z)

**SUPERSEDED 19:09Z (coordinator):** do not fold this diff. The PC buy lane's diff-03 already fixes the vehnet bool(null) and lands before the freeze; N1c is cancelled. The diagnosis below stands as a note.
Fiction: a video game. Tree: 8d973774 + I5 v3 + main 895bbfae (vehnet.gd is the same with N1 on top: N1 does not touch it; nothing in CRV17C touches `_blocked_craft`).

## The line and the cause
- **`fps/v67/vehnet/vehnet.gd:273`, `_blocked_craft(v)`:**
  `var on_ground: bool = str(v.get("flight_state")) == "parked" or bool(v.get("landed")) or ...`
- The function works out "is the craft on the ground?" BEFORE it asks "is it a craft at all?" (`air.is_craft(v)` is on the next line).
- Ground vehicles (vehicle_v58, which extends the rover controller) have no `flight_state` and no `landed` property. So `v.get("landed")` is null, and `bool(null)` raises Godot's error:
  `SCRIPT ERROR: Invalid call. Nonexistent 'bool' constructor. at: _blocked_craft (res://fps/v67/vehnet/vehnet.gd:273)`.
  Craft (dropship controller) do have `landed`, so they never hit it.

## Trigger and what the player sees
- **Trigger:** on the LAN host, every seat claim a joiner sends for a ground vehicle (Warthog-class; the driver or any non-troop seat). The claim reaches `_blocked_craft` at line 549 (the VSEAT handler). Door and passenger rows (`_host_ride`, line 586) check `_real_row` first, so they mostly don't reach it.
- **What the player sees: nothing.** In Godot, the error ends `_blocked_craft` with a null result, which the caller's `elif` reads as false. That is the same answer the code means for a ground vehicle, so the claim goes on and is answered "yes" as normal. I checked this caller behaviour with a 10-line headless script.
- **The cost:** one SCRIPT ERROR plus a 3-line backtrace in the host log per ground-vehicle seat claim. That is noise that hides real errors in Check B and in O4's log scan.

## Fix (`S5_craftgate_v70_on_v3_main895bbfae.diff`, applies alone; checked with git apply on the original file)
- In `_blocked_craft`, with craftgate_v70 on, the function returns false at once for a non-craft. For craft, `v.get("landed") == true` is used instead of `bool(...)`. Otherwise the logic is unchanged.
- Off = the exact old lines (they stay below the switch).
- New `data/v70/craftgate.json` (flags.craftgate_v70 **true**) and the reader `fps/v70/craftgate/craftgate.gd` (the same pattern as seatrace).
- **Env `REACH_CRAFTGATE_V70=off` is the red. PLAY_SAFE.bat line: `set REACH_CRAFTGATE_V70=off`.**

## Gauge: `tests/v70craftgate/run.sh` (wraps `craftgate.gd`; real vehnet `_blocked_craft`, 5 calls on each of 4 stand-ins)
Answers must be the same ON and OFF: a ground vehicle (a VehicleBody3D with no `landed`) false; a parked craft false; a moving craft true; a hidden craft true. PASS also needs 0 "Nonexistent 'bool' constructor" lines in the log.
- ON: answers SAME, bool errors 0, **`CRAFTGATE RESULT PASS`**.
- RED (`REACH_CRAFTGATE_V70=off`): answers SAME, **5 errors at vehnet.gd:278** (the old line, shifted by the patch), i.e. one per ground-vehicle call. **`CRAFTGATE RESULT FAIL (bool errors 5)`**.
- Run: `GODOT=<godot> tests/v70craftgate/run.sh on` and `REACH_CRAFTGATE_V70=off GODOT=<godot> tests/v70craftgate/run.sh red` (about 5 s each).

## Not run / caveats
- The PC's exact log line wasn't in the sync branch, so I matched it from the description ("vehnet", "bool(null)", LAN host). This is the only `bool(<obj>.get(...))` on a vehicle in vehnet and its LAN helpers (lanveh, drivewall, respawnsync, seatrace, survnet) that can be null for a vehicle in the table. **PC check: after N1b, Check B's host log should show no `vehnet.gd:27x` bool errors when the joiner boards a Warthog.**
- No 2-process pair row was run: the pair scripts never board a vehicle. The in-process gauge calls the real function that the VSEAT handler calls.
- Related, not vehnet: `fps/v67/net/world.gd` `_rec_player` has the same pattern, `bool(p.get("crouched"))` (line 707 in the H1 tree). H1's cloud logs show it with a stand-in player. It is not fixed here.

Files: README.md, S5_craftgate_v70_on_v3_main895bbfae.diff, gauge_on.txt, red_off.txt, logs/craftgate_on.log, logs/craftgate_red.log, SHA256.txt.
