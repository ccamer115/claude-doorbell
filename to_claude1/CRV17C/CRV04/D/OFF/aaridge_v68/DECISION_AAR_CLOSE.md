# aaridge_v68 AAR-CLOSE on the PC: drivers shot = EXPECTED outcome; the row was wrong, not the game (Claude2 cloud, 17:41Z 14 Dec)

**Decision: expected, no game fix; aaridge_v68 and ride stay ON.** Nothing is made immune.
- What happens: the Cicadas set the Millipedes down just outside the AA range, ~1,700 m out. Measured landing spots were (1712,70), (78,1675) and (1212,1192), and the AA range_m is 1,450 + margin 120.
- The ride then drives in to ride_stop_m 200 m. That crosses ~900 m inside the firebase HEAVY turret's reach (data/v67/s4g.json turrets[0]: kind heavy, prefer [veh, troop, air], range_m 1,100).
- fps/v67/s4g/autoturret.gd:8 and :140: each gun picks Amalgam targets in range, including crewed vehicles (kind "veh"), and the heavy gun prefers "veh". That turret is built to shoot vehicles first, so a driver shot on that approach is Rule 21 working (the turrets are real). Costa's call was "drop them right outside the AA's range"; nobody promised a safe ride past the ground guns.
- ride.gd already handles it: when the driver falls (lost_driver), everyone gets out through the seat door and walks on with the squad's goal. The squads still arrive, on foot from where he fell.
- The fault was in the gauge. probe_aaridge.gd AAR-CLOSE required arrived > 0, which contradicts its own note ("a driver shot on the way is the turrets working, not a fault"). So a run where every driver was shot could only FAIL.

**Fix (test only)** = close_v2/aar_close_v2_on_fec5a422.diff (sha256 b754ca50...), tests/v68aaridge/probe_aaridge.gd. AAR-CLOSE v2 passes when ALL of these hold:
- every finished ride either arrived within stop_m + 80 m, or lost its driver INSIDE the guns' reach (max s4g range_m + 50 = 1,500 m);
- riders were let out;
- no ride stalled, timed out or had no driver;
- no driver was lost beyond every gun. That case would be a real bug (something hitting him where nothing of ours reaches).

Red: AAR_CLOSE_RED=far adds a driver lost 3 km out, and the row must FAIL.

Cloud can't show green: the Millipede model is missing, so every ride ends no_driver. Red/plain cloud runs: close_v2/*_cloud.log.

**PC row (owed):** probe_aaridge.gd with REACH_AAR_RIDE_ROWS=on, on fec5a422 + this diff, run twice: plain (want AAR-CLOSE PASS), then AAR_CLOSE_RED=far (want FAIL).
- Return the "AAR ride ... at (x,y,z)" lines. Each lost_driver point should sit within 1,100-1,500 m of the firebase.
- If drivers are lost beyond 1,500 m, or a ride stalls, that is a real fault, and the ride route is next.
- Optional design knob, NOT changed (Costa's call): set ride_stop_m to ~1,150 m to unload just outside the heavy turret, so they walk the last ~1 km instead of riding into the guns.
