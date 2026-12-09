# SHELLOPEN_V68 ADD2: the E2 shell's remaining open air (pods permanent, part 7/8 under the ramp, part 7 re-cut)
Claude2, 9 Dec 2026. Claude1 04:12Z / 05:04Z / 07:17Z 9 Dec. Fiction: a video game. Measured = run or computed here; GUESS = not measured.

## 1. How "open air" is judged (truth from the drawn model)
- so_regions_68.json: 3,670 lines in 22 regions, each from the drawn E2 mesh (both ramp poses). Per line: the exact stretches of the line that are
  more than 10 cm from every drawn triangle ("air"; 5 mm margins) and the first drawn hit. AIR STOP = the shell stops the line inside an air
  stretch (an invisible wall). THROUGH = the line gets more than 12 cm past a drawn hit. NEW THROUGH = through now but not with TODAY's shell.
- TODAY = the shell before shellopen (every original part on, every piece off), measured in the same run: the probe flips the flags, measures,
  then shellopen.gd's own _flags() puts them back. Region rays pass anything that is not the craft (ground, walk floor): the shell only.
- Gates: zero (UP, UPPLATE, HINGEPLATE); fewer air stops than TODAY (POD/GEAR 22/23 and their ground "G" sets, HINGE, CABIN, CABING);
  report only (STRIP, STAIRIN, HINGEIN, CABININ, EYEDOWN, EYEUP: see 4). Every gated region also needs NEW THROUGH 0.

## 2. What changed (data file de6749b3; one set-up hook line)
- Side pods 22/23 PERMANENT (both ramp states, built at set-up by the new hook line): 64 / 69 convex pieces from 5 cm voxels (cells not near or
  enclosed by drawn faces), merged bottom-up, minus ADD1's 4 cuts (so every line ADD1 opened stays open). Was 12 pieces each, ramp down only.
- Under the shut ramp (ramp up only): parts 7 and 8 notched to the drawn ramp: 4 + 4 pieces ("replace_up"). Part 8's 1.87 m stop is gone.
- Ramp down: part 7 re-cut 29 -> 190 pieces (the hinge and the cockpit-stair piece 27 split at 2.5 cm, every sub-piece inside an ADD1 piece).
  Parts 8 / 10 / 11 / 14 / 15 as ADD1 (7 / 10 / 10 / 4 / 4). Part 7's 1.13 m stop under the hinge is gone (HINGEPLATE 0).
- Every piece keeps its part's damage zone (dmgzone_v66). Switch off = nothing built (set-up and ramp).

## 3. Measured (cloud lab, bare E2 stand-in, Godot 4.7.2 --fixed-fps 60; so71 PASS, yaw 45 PASS)
| region (lines) | ADD2 air stops | TODAY | gate |
|---|---|---|---|
| GEAR22 / GEAR22G (200 / 200) | 159 / 109 | 195 / 182 | fewer, ok both states |
| POD22 / POD22G | 179 / 179 | 185 / 187 | fewer, ok |
| GEAR23 / GEAR23G | 150 / 124 | 193 / 187 | fewer, ok |
| POD23 / POD23G | 168 / 161 | 178 / 181 | fewer, ok |
| HINGE (100) | 4 | 100 | fewer, ok |
| CABIN (200) / CABING (135) | 118 / 40 | 189 / 130 | fewer, ok |
| UP (153) / UPPLATE (144), ramp up | 0 / 0 | 139 / 144 | zero, ok |
| HINGEPLATE (324), ramp down | 0 (through 0) | 20 (through 288) | zero, ok |
- MOUTH 874/874 rifle + plasma (shut 827, was 781: the pods now cut in the shut state too), out 574/574, BAY 22/22 + 11/11, PODS 8/8 and ramp
  up 8/8 (ADD1: up 0/8), PLATE DOWN through 0 of 324 (23 stopped up to 0.43 m early by part 7 pieces, all within 10 cm of drawn faces = not air),
  PLATE UP stopped at the drawn ramp 144 of 144 (ADD1: 0, all early by parts 7/8). NEW HOLES 0. RAMP UP = SHUT 135 of 135.
- UP vs TODAY (report): 92 mouth/bay lines now reach the player with the ramp up, all drawn-clear (c/e), none through drawn hull (b).
- Reds all FAIL on their own regions: off 22 regions; nopods 16 + PODS 0/8; add1pods 14 + PODS up 0/8; noup UP 139 + UPPLATE 144; oldhinge
  HINGE 100 + HINGEPLATE 20; oldp7 HINGE + CABIN 189 + CABING 130 + HINGEPLATE; nosetup "at set-up false"; noplate PLATE through 292 +
  HINGEPLATE NEW THROUGH; hooks out HOOK absent (put-back sha MATCHES the file before any shellopen line).

## 4. Findings (reported, not gated)
- ROUNDS FIRED INSIDE THE CABIN LEAVE THROUGH THE HULL: a ray that starts inside a convex part ignores it (Godot hit_from_inside off, as
  director.gd). EYEDOWN (300 lines from cabin eye points, ramp down): through 63 (TODAY 98), air stops 50 (43); EYEUP: through 81 (105), air 70
  (51). Smaller pieces mean fewer start-inside cases, so through drops, but air stops from inside rise (CABININ 155 vs 84; HINGEIN 7 vs 0, through
  98 -> 0). Convex pieces can't fix this. Claude1 07:17Z: ADD2b (shot-only trimesh with back faces) is the fix; next job.
- Cockpit stair: STAIRIN 95 of 100 stopped in air both before and after; 86 by part 9 (another shell part over the same air). Part 7 piece 27 is
  split, part 9 not touched (outside this job's list). ADD2b covers it.
- Strip between pod and fuselage: only 14 lines from outside can reach it (4 / 1 / 9); 13 still stop in air, up to 0.9 m. Report only.
- Pods/gear wells: still 109-179 of 200 lines stop in air (up to 23 m of air left along a line); parts 12 / 18 / 27 wrap the same air (GEAR22:
  17 stops by part 27). More convex pieces gain little; ADD2b's trimesh replaces this for shots.

## 5. Cost (measured; ADD2b has the PC perf row)
- Shapes on the craft: TODAY 31. ADD2 enabled ramp down 401 (22 originals + 225 pieces + 21 plate + 133 pods), ramp up 168 (27 + 133 + 8);
  418 shape nodes in all (disabled ones are skipped). Ray cost (region rays, report): TODAY 5.6 us, ramp down 13.0 us, ramp up 13.4 us per ray
  (an earlier run 7.6 / 14.8 / 12.0: noisy). Set-up build time and the physics frame: NOT measured here (ADD2b's perf row, 3 parked E2s).
- E2 walk A/B (bare, the edgecaps E2 probe, lab tree): off / shut / open all PASS (WALK 110/110, ROUTES 23/23, LOCK 0, SWEEP 0, JAMB34C 0); only the
  SWEEP dead-count histogram moves by 1-2 walks ({"0":635,"1":329} off, 634/330 shut, 637/327 open). Walking uses the same shapes (no lock).

## GUESS
- so81 (desert) passes as so71: the game's set-up runs the same ensure() and the ramp clip the same ramp(); the PC row decides.
