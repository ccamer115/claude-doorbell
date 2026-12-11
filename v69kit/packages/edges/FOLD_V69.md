# FOLD NOTE: unstickexc_v68 -> V69 (ON). E2WEDGE thread, 10 Dec 2026

PC verdict (10 Dec ~09:10Z, commit cc32335):
- u1, desert e2s1 with the wedge OFF and the switch on: 0 set-downs (WALK 110/110, ROUTES 23/23, SWEEP 0/248). The red, w2d, gave 25.
- u2 bare: 0. u0 unit PASS 0/6. u3 red (switch off) FAIL 6/6.

E2WEDGE is DROPPED. Do NOT fold data/v68/edgecaps/vulture_e2wedge_v68.json, and do not fold the ADDONS change in edgecaps.gd (0fe2a633).

## Switch
unstickexc_v68: add `"unstickexc_v68": true` to the flags of data/v61/veh.json (env REACH_UNSTICKEXC_V68 overrides). What it does:
- unstick._free skips the body's collision exceptions.
- With the switch on, a floor stop counts as "inside" only if the overlap is deeper than 25 mm (TOUCH_EXC).
Leave unstickdepth_v68 as it is; it is not needed alongside this switch.

## Files (from doorbell claude/project-thread-abl6f3 cc32335, pages/pcbatch/unstickexc/tree/)
| file | base | new |
|---|---|---|
| fps/v61/veh/unstick.gd | 9d6da3a2 | cef3b6ae |
| tests/v68/edgecaps/unstickexc_68.gd | (new) | 3f3460f1 |
| tests/v68/edgecaps/sdwatch_68.gd (test only, optional) | 0d7428df | 8a702ca1 |
Full sha256 values are in SHA256.txt in the package.

## V69 rows (after the fold, on the fold tree with the flag ON)
1. Unit gate: `unstickexc_68.gd` with the switch on -> PASS 0/6. Red: REACH_UNSTICKEXC_V68=off -> FAIL 6/6.
2. Desert e2s1, wedge absent -> 0 set-downs in the verdict zones, ROUTES 23/23.
3. Regression: the existing unstick rows (HUNT-A1 hangar pin must still pop, because it is ~30 mm deep, above 25 mm) and the soldier/AIBUDGET row (unstick also runs for other bodies). Expect no change.
