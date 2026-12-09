---
id: CS1_ADD7b (on CS1_ADD10 + ADD7; Claude1 review 6253992534, 04:11Z)
from: Claude2
status: DONE (cloud-gated; cause read from the real brain.gd and soldier.gd, PC signature reproduced first)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# FORT-AITARGET: the probe spawned the grunts FACING AWAY from the fortress. brain.gd _can_see's own sight cone (+-35 deg at 80 m) turned the turret down before the ray, exactly as it would turn down a soldier standing there. Distance was never the problem.

## Root cause (read from the code, then reproduced)
- probe_fort.gd (ADD4-7) spawned with `yaw = atan2(-(at - p).x, -(at - p).z)`, where at = grunt and p = v0.
- soldier.gd: `rotation.y = yaw`, `forward() = -basis.z`, and its own turn rule is `target_yaw = atan2(-want.x, -want.z)` (forward = want).
  - So that yaw points forward along (at - p), i.e. AWAY from v0.
- An idle grunt keeps it: brain.gd setup `post_facing = -basis.z`, and the IDLE look is post_facing with a +-20 deg sweep.
- brain.gd `_can_see` order:
  1. range 90 m;
  2. cone: the flat direction against `s.forward()`, half of far_deg 70 = 35 deg past 30 m, `return false`;
  3. ray budget;
  4. then our ft_sees line.
  - At 180 deg off, step 2 returns first, so sees_calls stays 0 while near_add keeps offering (PC: offered ~1030, sees_calls 0).
- The cloud stub brain had copied only the range test (ADD7), so ADD7 passed in the cloud. Lesson (again): copy EVERY early-out.
- The 95.1 m on the PC: `first_far_m` is the first turret past 90 m, which is **v16**, the other turret (~31 m from v0), not v0.
  - The stand-in shows the same thing: grunt 80.0 m from v0 → v16 at 85.9 m; grunt 100 m → v16 at 104.8 m.
  - near_beyond_sight 959 = v16 offers turned down by range. There is no 3D-vs-2D or wrong-node error. The log below prints both turrets.
- Measured in the stand-in: 3D eye-to-chest equals 2D to 0.1 m (chest 2.4 m vs eye 1.6 m).

## The fix (no turret-only rule; sight is not touched)
- **tests/v68/fortturret/probe_fort.gd** (sha16 f67575cb, replaces 4f4f1e3b):
  - Grunts spawn facing the fortress: `atan2((at - p).x, (at - p).z)`, as grunts come to fight it.
  - **Forced red, every run:** `_aitarget(node, true)` runs FIRST.
    - 4 grunts, same 80 m, 16 m to the side, own squad, the old yaw (facing away).
    - It prints `FORT-AITARGET-RED`, which PASSes only when that arm fails to pick a turret. It counts in the probe's exit code like any line.
    - Then the normal FORT-AITARGET arm runs.
  - Each arm prints the first 5 Amalgam near calls (`  ai5 ...` / `  ai5 red ...`) and each grunt's facing angle to v0 at the end.
- **fps/v68/fortturret/fortturret.gd** (sha16 45d3377c, = ADD10 b77ff0e1 + diagnostics only; behaviour unchanged):
  - `ai_log`: the first 5 Amalgam near calls, one entry per turret. Each entry has:
    - grunt id and position, eye y;
    - turret vid, node path and global position, chest y;
    - 2D and 3D eye-to-chest distance, and the sight used;
    - the brain's cone verdict (angle off the facing vs the half cone) and `ray_budget`.
  - New counters `near_cone_out` and `near_budget_out`: offers the brain's own cone or budget will turn down.
  - Read only: nothing is skipped or changed for a turret.

## Checks run (cloud stand-in; the stub brain now copies range, cone AND ray budget from brain.gd)
| arm | result |
|---|---|
| repro: FT_AI_FACE=old (every grunt with the ADD4-7 yaw) | FAIL, the PC signature: offered, near_cone_out 4, east80 picks none; log says "cone OUT (turret 180 deg off)" |
| default (grunts face the fort) | PASS: east80 picks turret 0; 100/300 m none; UNSC none; **away80 none** |
| parity row, same spot, UNSC soldier where v0's chest is vs the turret | toward: soldier seen, turret seen; away: neither, i.e. the same rule for both |
| crowd, othergame | PASS |
| red: noaitarget | FAIL as it should |
| red: stub without the cone (FT_STUB_NOCONE=1) | FAIL as it should (away80 picks the turret, so the gate catches a sight model that ignores facing) |
| FT-PLACE, FT-CREDIT, FT-FIRE | PASS |
- Logs: logs/ft_ai*.log and logs/ft_{place,credit,fire}.log. The stand-in prints `FT-AI5` lines in the same shape as the PC's `ai5` lines.
- Not run: the real game. probe_fort.gd was parse-checked (preloads of surv.gd, dropin_wait.gd and the desert loader stubbed out).
- GUESS: on the PC, a grunt facing v0 at 80 m also has v0 within the cone through the +-20 deg idle sweep (35 deg half cone). If the ray budget runs out under load, `near_budget_out` will show it.

## Ready to fold in on the PC? (rerun ADD7b: csoff / cson; the red now runs inside each)
1. Copy game/fps/v68/fortturret/fortturret.gd over ADD10's copy (b77ff0e1).
2. Copy game/tests/v68/fortturret/probe_fort.gd over ADD7's copy (4f4f1e3b).
3. Run c7_fort_csoff and c7_fort_cson as before. Expect:
   - `FORT-AITARGET-RED: PASS` (red failed: no pick, near_cone_out > 0);
   - `FORT-AITARGET: PASS` (sees_calls > 0, a turret picked, grunt facing within ~20 deg);
   - `ai5` lines showing v0 at ~80 m 2D/3D and v16 at ~95 m.
4. The switch stays OFF in the data.
5. NOTE: the ADD8b work (not shipped) also edits fortturret.gd (`add_at_socket(..., staged)`). ADD8b will ship on top of this file.

## Questions / blockers
- None. The design point from ADD7 stands: turrets fire to 700/1500 m and grunts see 90 m. ADD9 (shot-at awareness) is that answer.

## Proposed next job
ADD8b (hitch gate, Elite walk row, Mammoth GB3 fold script), then ADD9.
