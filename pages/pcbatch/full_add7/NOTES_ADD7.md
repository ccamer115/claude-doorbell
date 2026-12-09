# EDGECAPS_V68 FULL ADDENDUM 7: the death gate (walks while dead do not count)
Claude2, 9 Dec 2026. Claude1 ruling 03:18Z 9 Dec. Fiction: a video game. Measured = run here; GUESS = not measured.

## Why (from Claude1's PC result, FULL_ADD6 tree 2)
34e (desert, death camera on) FAILED on 3 LOCKED walks, all during the death camera: walk 309 SWEEP (cockpit) 'Dragonfly bomb',
324 and 339 JAMB34C 'Crushed by a falling craft'. 34u (death camera off) PASSED. Ruling: E2 caps stay ON; the gauge must not count
walks sampled while the player is dead or in the death camera; pause on death, resume after the respawn; a red that keeps counting.

## What changed (one test file: tests/v68/edgecaps/probe_e2_68.gd, ADD6 f16ddd29 -> f0aa095f)
- DeathGate node (after the game every physics tick, reads only): marks the current walk when vitals.deaths goes up, the C1DeathCam node
  is there, or health is 0.
- Every gauged walk (ROUTES, LOCK, SWEEP, JAMB34C) runs under the gate: before it starts, the probe waits while the player is dead (up to
  30 s), then 0.5 s. A marked walk is not counted: "E2EDGE68 DEATHGATE walk <n> <phase> (try k): paused, <what> during the walk; ...".
  It is walked again with the same walk number ("W <n> <phase> again (try 2)" in the E2HOLD log). After 4 marked tries it is VOID.
- killat=<n>,... forces one death at the start of those walks (game.vitals.damage, as --redhold). --redcount = the red: marks, keeps counting.
- With no death, the walks run tick for tick as ADD6 (measured: the cloud logs match ADD6 line for line apart from the new lines).
- ADD6's --redhold red is not gated (it measures during the camera on purpose) and still FAILs.

## Measured (cloud; lab stand-ins for vitals / the 7 s death camera / respawn, as ADD6)
- Lab numbering = the PC's: walk 309 = SWEEP cockpit start (0, 5.2, -12.6), 324 and 339 = JAMB34C (matches Claude1's report).
- killat=309,324,339 --redcount: FAIL, LOCKED exactly walks 309 (SWEEP 8 of 8), 324 and 339 (JAMB34C 8 of 8).
- killat=309,324,339 (gate on): PASS, 3 walks paused and walked again, 0 VOID, 5.3 s of waiting.
- One death mid-walk (LAB_KILL_AT=990, the ADD6 reproduction of the PC 34d pattern): gate PASS (walk 295 paused); --redcount FAIL (SWEEP 1, as ADD6).
- Bare on PASS, bare off FAIL (38 locks, as ADD6), --redhold FAIL (0 / 8 / 0), no deaths: PASS.

## GUESS
- 34f passes on the PC if the 3 deaths were the only cause (the PC tags said deathcam on all 3; not re-run here).
- The real game's respawn sets health above 0 and frees C1DeathCam (the lab copies that from the master code; the PC row shows it).
- BLASTCOVER on (34fb) can stop the Dragonfly bomb death only if a hull covers the player on all rays; crush deaths are not blasts.
