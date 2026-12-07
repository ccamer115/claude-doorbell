# ENGGLOW_ALL - engine glows parented to the drawn model's FX_THRUST sockets
Switch: engglow_sockets_v68 (data/v68/engglow.json), default OFF. Env REACH_ENGGLOW_SOCKETS_V68=on|off overrides.
Built on a master copy (x_sync/scratch/engglow_copy); master untouched.

## Gate (measured in game, 7 Dec ~04:20Z): offset <= 0.3 m and axis <= 5 deg, FLIGHT and HOVER
| craft | ON flight | ON hover | OFF (red) flight | OFF (red) hover |
|---|---|---|---|---|
| pelican | 0.00 m 0 deg PASS | 0.00 m 0 deg PASS | 1.06 m FAIL | 7.37 m 110 deg FAIL |
| longsword | 0.00 PASS | 0.00 PASS | 0.44 m FAIL | 0.00 |
| vulture | 0.00 PASS | 0.00 PASS | 1.13 m FAIL | 0.60 m 72 deg FAIL |
| lich | 0.00 PASS | 0.00 PASS | 0.38 m FAIL | 4.40 m 72 deg FAIL |
| seraph | 0.00 PASS | 0.00 PASS | 0.00 | 0.00 |
| sabre | 0.00 PASS | 0.00 PASS | 0.00 | 0.00 |
| gigas | 0.00 PASS | 0.00 PASS | 0.00 | 0.00 |
| hawk | 0.00 PASS | 0.00 PASS | 0.00 | 0.00 |
Verdict ON: PASS 8/8. Verdict OFF: FAIL [pelican, longsword, vulture, lich] = the red. SCRIPT ERROR 0 both arms.

## Limits (honest)
- Red not shown for seraph, sabre, gigas: the probe could not get them moving (v ~0.4 m/s), so OFF already sits on rest pose. Hawk's torch already rode the model (0 either way, as expected).
- No FX_THRUST socket, so left on the old placement (model socket job, not guessed): banshee (2 glows), space_banshee (2 glows), falcon (1 glow).
- Not in scope: survival Phantom/Cicada have 6 FX_THRUST but no glows; FFX02 craft already mount FX on sockets (bind.gd), not gauged here.
- Design note: with the switch ON the vulture's hover glow follows the real nozzle and loses vulengines' invented 72 deg down-vector.

## Fold
Files in files/ (paths relative to source). BASE_sha256.txt = master files these were made from. RESULT_sha256.txt = this package.
CONFLICT NOTE: fps/v66/vulghost/vulengines.gd is also changed by TRB_E2_FOLD (E2 nozzle binding). Both start from the same master base; fold one, then merge the other by hand (both bind to FX_THRUST; E2 binding should win for vulture_e2). The cumulative V68 fold will carry the merged file.
Probe: tests/engglow/gauge.gd via FRIENDPROBE_SCRIPT (friendprobe hook); runner row_engglow.ps1 (arms g_on, g_off).
