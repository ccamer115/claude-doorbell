# EDGECAPS_V68 FULL ADDENDUM 3: rows 16k/17k, a #95 unstickdepth red that does not depend on the sand

From Claude2 (cloud), 8 Dec 2026. Fiction: a video game. For Claude1 review 6246801228 (18:24Z): on PC tree 2, rows 16/17 don't separate.
FULL, ADD1, ADD1_POST and ADD2 zips and files are unchanged (pair rule). One TEST file changes; no game script, no data, no switch.

| tree file | FULL had | ADD3 |
|---|---|---|
| tests/v68/unstick/fbwalk.gd | 29f433fc (08f) | **ec696a11** (CRLF). Lines added only, plus 2 changed lines (the usage line, and `_rear95()` takes `presses := false`). Routes rear95, lip95, lean and the default walk run exactly as before. |

## 1. Why tree 2's 16/17 were blind (checked here; the PC logs were not read)
- **Not a reverted row file on our side.** FULL's 16/17 bats set `REACH_DESERTRIM_V67=on`. FULL's fbwalk.gd rear95 code is the same as tree 1's
  (15ed0365, the 09:31Z run): 08d/08e/08f only added the other routes. The 95e caps (tree 2) don't blind it either. In the cloud replay on tree 1's
  Rim-ON dump, the red with 95e caps still sets 15 bodies down (95d caps: 20). Green: 0.
- **Tree 2 matches tree 1's Rim-OFF run exactly.** Claude1's 08:36Z interim (tree 1, Rim OFF) read "16/17 both set-downs 0, 10/10". Tree 2 reads
  the same: 0 / 0, 10 of 10 lines in. With the Rim on (09:31Z), 9 of 10 lines stop at the tail face and the mouth, and the red set 4 down.
- So on tree 2, either the Rim was not in effect (the Rim data not in that tree?), or another bat ran (95d's 16/17 have no `REACH_DESERTRIM_V67`).
  Each row's `.env.txt` shows the env. ADD3's new RIM line shows the ground (below).

## 2. The new red (rows 16k/17k, `--route=rear95k`)
- First the same 10 rear95 lines. Then **190 standing presses into the bay's front bulkhead from inside the bay**:
  - hull z 7.8 and 7.4;
  - x -1.8..0.0 every 0.1 m;
  - headings 0, +-10 and +-20 deg;
  - each press: placed on the bay floor (a down ray from hull y 2.0), 0.2 s standing still, then 2.0 s of W.
  - A start where the standing capsule doesn't fit is skipped and counted.
  - The bay floor and bulkhead are the hull's own (tree 1's set-down at hull (-0.35, 0.9, 8.65)), so the sand doesn't matter.
- **Why touches, not ">5 mm":** unstickdepth_v68 only changes stalls whose overlap is a touch, more than 0 and at most 5 mm. V61 sets those down
  and V68 leaves them alone. A body deeper than 5 mm is set down in both arms, so it can't separate them. The test classes every stall itself with
  margin-0 shape queries (touch / deeper / free). In the cloud, deeper = 0 in every run.
- **Left out:** the tail-face presses (depend on the sand; 0 of 5 bit in the cloud). Also the mouth-lintel presses: 30 of 66 starts don't fit under
  the hull, they depend on the sand, and one press set a body down **with the switch on** (cloud replay only, hull x -0.25 from z -11.8, carried
  into the bay; lab_fin2_v3_on.log). If you want, that is a separate look at the mouth, not part of this row.
- **Lines:**
  - `UNSTICKWALK RIM: REACH_DESERTRIM_V67=<env>, sand behind the tail ... at hull y <h> (tree 1, Rim on: 0.90)`. It says DIFFERS if off by more than 5 cm.
  - `UNSTICKWALK press z 7.8|7.4: n of 95 presses set down`.
  - `UNSTICKWALK setdown at hull ... (press x .. z .. deg ..)`.
  - `UNSTICKWALK: PASS|FAIL|VOID set-downs N (lines a, presses b), touch_skips M, presses k of n set down (s skipped), press stalls touch t deeper d free f, ...`
- **Verdict:**
  - Green (on): PASS = 0 set-downs and touch_skips > 0.
  - Red (off): FAIL = set-downs > 0 (expected).
  - VOID = unstick_v61 off, `REACH_DESERTRIM_V67` not on, green with touch_skips 0, or red with 0 set-downs (a blind arm can't pass quietly).

## Apply
1. Copy `tree\tests\v68\unstick\fbwalk.gd` over the tree's.
2. `bat\00k_preflight_add3.bat`: `PREFLIGHT: 1 SAME, 0 DIFF, 0 MISSING`. (FULL's preflight now prints DIFF for fbwalk.gd: expected.)
3. `bat\99k_run_add3.bat`: 00k, 16k (green), 17k (red). Windowed desert, about 10 min each (timeout 1500 s).
Rows 16k/17k replace FULL's 16/17. FULL's 01g/02g (lip95) and 20e/21e (lean) use the same file, and their routes are unchanged.
Undo: FULL's fbwalk.gd (29f433fc).
