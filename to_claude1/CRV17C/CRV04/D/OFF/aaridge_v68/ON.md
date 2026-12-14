# aaridge_v68: ON (data flip only, base PC main fec5a422), written 2026-12-14T15:32Z
What it is: Costa 7 Dec 22:19Z, "drop the squads over the ridge ... aware of the AA's range and drop them right outside the AA's range". Survival Cicadas pick a landing spot past every live AA gun's range + margin, and the leg's bend is pushed out of range. With it ON the Millipede ride-in (Costa 00:59Z 8 Dec, value ride: true) is ON too.
Why it was OFF: no reason written ("every number a GUESS, unratified").
Change: data/v68/aaridge.json flag false -> true + comment (diff 95e01934). No code change.
Cloud rig: the cloud tree has no unsc_fb_command_R3.glb, so Firebase Command's guns never bind ("FORTRESS GUNS: no Firebase Command"), and the shipped probe sees no AA at all. cloud_rig_probe_aaridge.gd.txt = the shipped probe plus a stand-in B_firebase_command with the 3 gun mounts (positions GUESSED: roof 16 m up, AA pods 18 m east/west). Not delivered as code.
Measured with the rig (tests/v68aaridge/probe_aaridge.gd rows, 330 game s):
- ON: AAR-LAND PASS (3 of 3 ships landed, none downed), AAR-RANGE PASS (closest flown gap +117 m), AAR-PLAN PASS (8 spots). Ships land ~1,700 m out (old spots 270-330 m, inside the 1,450 m AA range).
- OFF (REACH_AARIDGE_V68=off): FAIL, ship 0 shot down, gap -392 m. Red REACH_AARIDGE_CONTROL=inrange: FAIL, ship 0 shot down, gap -433 m.
- Ride-in rows (REACH_AAR_RIDE_ROWS=on): AAR-RIDE / AAR-CLOSE FAIL in the cloud: 6 Millipedes set down, 0 boarded, 5 "no_driver". Cause = cloud rig: RuwaaShadow_R5c.glb (the Millipede) is missing, so it has no seat/door nodes (RIDEDBG: seatinfo false). When a ride gets no driver the squad walks on from the landing spot (same as with ride off), so the downside on the PC is "they walk".
- Probe note: after a ship is downed the survival clock stops in the cloud runs (watchdog ends them); seen in OFF and red only.
PLAY_SAFE line: set "REACH_AARIDGE_V68=off"   (ride only: set "REACH_AARIDGE_RIDE=off")
Owed on the PC (real Firebase Command + Millipede): probe_aaridge.gd with REACH_AAR_RIDE_ROWS=on, ON vs off. If AAR-RIDE fails there, keep aaridge ON and turn ride off with REACH_AARIDGE_RIDE=off plus a reason.
