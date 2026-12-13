# CRV17C B5 KEEPCLIMB: keep_climb red with the 50 m/s Drawbridge stall, diagnosed and fixed (cloud, 13 Dec ~18:40Z)
Fiction: a video game. Tree: 8d973774 + main 895bbfae + I5 v3 (61f92b37), stand-in model, flat ground, sync PLAY.bat env. Nothing pushed.

## Two diffs on v3 (both `git apply --check` clean on v3)
1. `dbstall50_OFF_on_v3.diff` (sha 0d414da7): the stopgap. One data line, dbstall50_v70 false. PLAY_SAFE line kept.
2. `dbstall50_swing_fix_on_v3.diff`: the fix. It keeps the 50 m/s stall and the nose falls through again. Use it INSTEAD of diff 1 (with diff 1 the fix does nothing, because it only acts while dbstall50_v70 is on).

## Cause (measured, `logs/tron.log` vs `logs/troff.log`, 75 deg climb at full throttle, no stick)
- This is not mushing and not a deep stall. In both runs the wing stalls, the air swings the nose onto the fall, and speed comes back at once.
- The swing stops when the angle of attack is back under 0.35 x the 18 deg stall angle (stallflight.json `stall_swing_until`). After that, the nose holds where it is, as the no-assist rule says.
- With the old 63.6 m/s stall, the swing ended with the nose at **-10.3 deg** (at 79.8 m/s). That passed the -10 bar by 0.3 deg, so it was a near miss already.
- With 50 m/s, the wing flies again sooner (at 68.6 m/s), so the swing ends earlier, with the nose at **-8.6 deg**.
- The craft then holds a -8.6 deg dive at full throttle. The 5,202 m "sink" is a gauge artifact: the arm never sees -10, so it runs its full 200 s of hands-off dive (259 m/s, past the top speed by diving).
- Its real height loss to recovery was smaller than before (peak 7,396 m, flying again at about 7,359 m).
- So the -10 bar was tuned on the old stall. But the feel point behind it is real: with 50 m/s the nose stops just under the horizon and the craft sits in a shallow dive instead of falling through. That is less of a "nose falls through" than Costa's rule asks for.

## The fix (switch dbstall50_swing_v70, ON in data, under dbstall50_v70, Drawbridge only)
- `data/v70/dbstall50.json`: values.stall_swing_until 0.25 for craft_ids ["pelican"], plus flag dbstall50_swing_v70 true.
- `fps/v70/dbstall50/dbstall50.gd`: `swing_on()` and `swing_until(id, d)`. The env `REACH_DBSTALL50_SWING_V70=on|off` wins.
- `fps/v69/stallflight/stallflight.gd`: one line, where the swing ends. It uses the Drawbridge's 0.25 only while dbstall50 is on. A test `--set=stall_swing_until=` still wins. Every other craft, and the Drawbridge with dbstall50 off, reads 0.35 as before.
- No assist is added. It is the same air swing onto the fall, which now ends at a smaller angle. There is no stick input and no recovery help.

## Results (logs/)
| Run | keep_climb | Lowest nose | Height lost from the top | Stall speed |
|---|---|---|---|---|
| v3 as is (dbstall50 on, no fix) | FAIL | -9 (-8.6) | 5,202 (gauge never stops) | 50 |
| **fix ON** | **PASS** | **-13** | **555 m** (old 537) | **50.00** |
| red `REACH_DBSTALL50_SWING_V70=off` | FAIL | -9 | 5,202 | 50 |
| dbstall50 off (old Drawbridge) | PASS | -10 | 537 | 63.6, unchanged |
| Crossbow climb (`--craft=falcon`) | PASS | -10 | 448 | 50, unchanged |
- stall50 slowlevel (`--arm=slowlevel --control=stall50`): PASS, stall 50.00, holds 60 m/s level. unit arm: PASS.
- **G16 regression pack on the fixed tree: 27/27 OK** (4 reds fail on purpose). `logs/g16_regpack_27rows_fixed.txt`.
- **J7 stall table: identical** to /mnt/project-files/CRV17C/J7/table_on.md (13 rows). The fix changes no stall speed.
- The two changed .gd files have 0 parse errors (--check-only).

## Feel change, flagged for Costa
After a hands-off stall, the Drawbridge's nose now falls to about -13 deg before it holds (old 63.6 m/s stall: -10; 50 m/s without the fix: -8.6), and it loses about 555 m (old 537).
Tried: 0.20 gives -16 deg and 643 m; 0.216 (0.35 x (50/63.6)^2, a rule that scales with the stall speed) gives -15 deg and 614 m. 0.25 is the value closest to the old height loss.

## Rerun
`climb.sh <tree> <tag> --arm=climb` (sources the sync PLAY.bat env; extra env goes in `EXTRA="K=V ..."`). The cloud trap applies here too: move fps/assets/models/dropship.glb.import aside first.
