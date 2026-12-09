# EDGECAPS_V68 FULL ADDENDUM 6: the live-survival walk hold (E2HOLD)
Claude2, 9 Dec 2026. Claude1 reviews 6252417135 + 6252419325. Fiction: a video game. Measured = run here or read in a file; GUESS = not measured.

## What the PC logs show (measured, EDGECAPS_ADD5_PC_logs.zip sha 0a223411)
- 34c and 34d ran the same survival game line for line: Dragonflies launched at 13:00 and 14:30 (one aimed at (131-132, 46, -54/-55), the body
  in the Vulture's cockpit), back on bomb runs from 15:30; Titan Beetles 0 and 1 standing 116-153 m off with the player as their target;
  "16:12 Firebase Command DESTROYED (last: beetle Titan Beetle 1)", LOST, END SCREEN at log line 221-223 in both; "squad lost t=1034.45" in both.
- The locks come after that, in the late walks: 34c one SWEEP walk 8 of 8 (histogram {"0":179,"1":64,"2":4,"8":1}); 34d one SWEEP walk 8 of 8
  ({"0":178,"1":69,"8":1}) and two JAMB34C walks (6 and 8 of 8). 34s (REACH_SURVIVAL_V67=off) is clean. 34d CORNER 0.
- The game prints no line when the player dies, so the logs cannot show a death.

## The likely cause (read in the master code, not yet measured on the PC)
- fps/systems/vitals.gd damage(): at 0 health, deaths + 1, cancel_inputs(), then deathcam.begin() (fps/v66/c1/deathcam.gd, deathcam_v66, #48;
  34d's env has REACH_DEATHCAM_V66=on; data seconds 7.0, Costa 29 Nov: "make it like 7 seconds"), and the respawn only when the camera ends.
- demo.gd _physics_process: `dying_c1 = deathcam.running(self)` -> `cmd = {}` ("the dead body stands still, the world runs on").
- So for 7 s (420 ticks) the probe's W does nothing. One 8-direction probe is 8 x 31 = 248 ticks: a death during the late walks gives one
  8-of-8 walk (or 6 of 8 when the camera ends partway through), then the respawn and walks as before. That is the PC's pattern.
- What could kill the player in the parked Vulture's cockpit: the two Beetles firing at him from 116-153 m (beetle_drive.gd fires inside
  fire_r_m 450 m at the aim point = the player), and surv.gd _burst(): a Dragonfly bomb hurts the player on foot by distance alone
  (`dp <= R -> vitals.damage`), with no wall or hull test. GUESS: one of these killed him through the hull.

## Cloud lab (measured; stand-ins, lab only, not shipped to the tree)
A lab copy of the bare game (cloud/lab/lab_holdgame.gd) adds stand-ins written from the master code: vitals (damage, deaths, the 7 s
C1DeathCam node, then the respawn 30 m off), the body's cmd = {} while the camera runs, and a survival node (clock, blast, run_lost).
- No death: PASS, 0 game-hold stretches (desert_lab_nokill).
- One death at survival clock 16:30, during the cockpit walks: exactly one 8-of-8 walk, histogram {"0":175,"1":72,"8":1}, the PC's signature;
  the walk is tagged "game hold: deathcam 298 ticks; deaths +1" (desert_lab_kill990).
- One death at 18:03: the JAMB34C replay locks 8 of 8 (as 34d did), tagged deathcam (desert_lab_kill1083).

## What ADD6 adds (one test file; no game code)
tests/v68/edgecaps/probe_e2_68.gd f16ddd29 (ADD5's c38288ee + the E2HOLD monitor). The monitor is one Node that runs after the game every
physics tick and only reads. It logs:
- every walk's start: `E2HOLD W <n> <phase> t <game s> wall <s> surv <survival clock> hp <health> deaths <n>`;
- every stretch with a game hold (death camera, game or tree paused, player inactive, not on foot, a menu that stands the body (desert map,
  shop, requisition, squad, Esc), the probe's move command cleared): `E2HOLD STRETCH`;
- every hit (`E2HOLD HURT`, with last_damage), death (`E2HOLD DEATH`), survival blast within 40 m (`E2HOLD BLAST`), craft shove (`E2HOLD CRAFT`);
- a tag on every LOCKED and ROUTE stop line: the walk, its time, the holds seen during it;
- `E2HOLD LOCKS: n LOCKED walks, k during a game hold, m with none (a cap or geometry lock)`.
It is on by default in desert mode (holdlog=on|off). Bare rows run it with holdlog=on. The PASS/FAIL rule of the probe is unchanged.

## Rows (ROWS_ADD6.md)
31e green, 32e geometry red, 41r hold red, 34e (34d logged), 34u (death camera off: the cause A/B), 34p (Claude1's proof row, E2 caps file
moved aside for the row by aside_row.ps1, put back and SHA-checked).
How to read them: if 34e's LOCKED walks are tagged deathcam and 34u has none with a game hold, the hold is the death camera, and the caps are
cleared (34p then only adds the switch-off locks, tagged none, plus any deathcam lock).

## Proposed fix (GUESS until 34e/34u)
The hold itself is the designed 7 s death camera, not a walking bug. The bug worth fixing is what kills the player inside a closed craft:
blast and Beetle splash damage that ignores cover. Proposal (not built; a V68 item): a cover test from the burst to the body's chest against
the world and craft hull layers; a hull in between cuts the damage (as foefire's open-seat share does for seats). Switch OFF, gauge + red.
34e's DEATH lines (last_damage) say which damage path to fix. For the caps verdict, Claude1's call: run E2 desert rows with survival off (34s),
or count only the "with none" locks of E2HOLD LOCKS.

## Also noted (Claude1 23:25Z on ADD4)
PC depths run a few mm deeper than the cloud's (17k mouth rescues 5.1-6.9 mm vs the cloud's 0-3 mm; 16k one rescue 12.07 mm). JAMB34C's CORNER
test is position only (3 cm, flat), so mm depth differences do not change it; keep it in mind for any depth gate on the E2.
