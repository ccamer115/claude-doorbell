# helischeme_v2_v66 (#87 hover/VTOL scheme): NOT turned ON. Turning it on today would ship broken hover controls. HOLD OFF; reason and deciding step below. 2026-12-14T14:57Z (date -u), Claude2 cloud thread "Clear red items"
## What I found (static, on fec5a422)
- heli2.gd on() was hard-wired false in the Step 6d fold (12 Dec, comment "helischeme_v2_v66 never shipped: off"). The data flag was read by nothing.
- That fold also removed the scheme's THRUST hook. heli2.tick(c, dt, cmd) (heli2.gd:60, the W/S/A/D/Space/Ctrl thrust with drag) has no caller anywhere: the old "flight.gd heli_tick (first lines)" hook named in heli2.gd's header is gone.
  - Only the MOUSE hook is left (flight.gd:68: if Heli2V66.active(c), mouse X yaws and mouse Y aims the gun).
- So restoring the switch alone (tried: diff helischeme_restore_ATTEMPT_not_shipped.diff, NOT shipped) gives a half-wired scheme on every hover craft:
  - The mouse no longer pitches the hull (the new scheme's gun aim).
  - The keys still run the old bfheli thrust (W climbs).
  - A pilot can't fly either scheme properly. That is the risky, unproven late change the 13:46Z note rules out.
- Cloud probe (tests/v66heli2/probe_axes.gd) can't settle it either way: craft move 0 m on every key in BOTH arms (cloud rig; pelican "not seated"). logs/probe_axes_on_cloud.txt.
## What it needs before ON (deciding step)
1. Re-add the tick hook in fps/v66/bfflight/flight.gd heli_tick, as the header describes: if Heli2V66.active(c): Heli2V66.tick(c, dt, cmd); return.
2. Re-check vtolkeep (its header says "heli2.gd tick (drag, when #87 is folded)").
3. Run the AXES probe on the PC/laptop with a real seated craft (hawk, falcon, pelican, vulture): every bar PASS ON, FAIL with REACH_HELISCHEME_V2_V66=off, and --control=leak RED OK.
4. Costa flies it. Its numbers are marked "GUESSES until Costa flies it", and it changes how every hover craft flies, so the flight_tape golden (Drawbridge = pelican, a hover craft) will move. That is a documented re-record event, not a silent change.
- ON date: the session after Costa's test flight. Owner: the flight lane (not cloud: needs a seated craft).
- PLAY_SAFE (for when it goes ON): set "REACH_HELISCHEME_V2_V66=off". The in-game "Old hover controls" option (heli2once_v70) stays as the player's own fallback.
