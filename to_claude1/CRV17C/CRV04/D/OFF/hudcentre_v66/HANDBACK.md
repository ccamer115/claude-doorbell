# OFF row hudcentre_v66: ON in data (2026-12-14T15:04:19Z, cloud, base PC main fec5a422)
What it is: one reticle per vehicle seat at screen centre, guns go where it points (PT1412 #74/#81/#85), plus hudc2 rest-bore camera.
Why it was OFF: V67 PC physics stall (~138 ms steps) from the hudc2 bore ray walking the vehicle tree every frame (Claude1 18:21Z 4 Dec); PC bats set REACH_HUDCENTRE_V66=off.
Why ON now: the fix is already on main: V67 BORECACHE (fps/v66/hudc/hudc.gd aim_ray cache per vehicle, rebuilt on seat change or every 60 physics frames; red REACH_HUDC_CONTROL=nocache). Costa rule 14:07Z: nothing ships OFF.

## Change
- data/v66/hudc.json flags.hudcentre_v66 true (+ doc note). 1 file. Diff hudcentre_v66_ON_on_fec5a422.diff (sha 93db1363...), applies clean on fec5a422.

## Checks (cloud)
- Data read: probe_hudc.gd with no env prints "hudcentre_v66=true" (probe_hudc_on.log). Its table is all SKIP in the cloud (aircraft spawn in flight, ground vehicle glbs are not in the cloud tree): HUDCPROBE PASS (0) with 0 judged rows = INCONCLUSIVE, and its offset red MISSED for the same reason.
- unit_restbore.gd (hudc2 logic, no game boot): PASS 3/3; red --control=norest2: REST-WRITE + REST-SEAT FAIL (2.94 deg), RED OK.
- probe_borecache.gd: FAIL in cloud only because cloud vehicles have 0 collision objects (stand-in trees), so cache 49.8 us vs walk 46.9 us cannot show the 4x; same hits true, cache used (1500 hits / 5 builds). Cloud artifact; the real number is a PC row.

## PLAY_SAFE
- set "REACH_HUDCENTRE_V66=off": already in GATES_fec5a422/PLAY_SAFE_fec5a422_full.bat line 8.
- TRAP: per 4 Dec notes the PC's normal PLAY bats ALSO set REACH_HUDCENTRE_V66=off. That line must come OUT of the normal PLAY bat (keep it only in PLAY_SAFE) or the ON ships as OFF.

## PC rows owed (deciding)
- probe_borecache.gd on the PC desert: cached <= 60 us and >= 4x the walk (PASS line), and --red FAIL.
- probe_hudc.gd windowed --win=1122x1076: every gun row PASS; REACH_HUDC_CONTROL=offset red FAIL.
- One perf_game pck walk vs off: no step stall (was ~138 ms from t~8.3 s). If any of these fail, set the flag back and log the row.
