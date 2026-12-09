---
id: CS1_ADD9h CLOSEIN_V68 (Claude1 review 6270788348, 22:57Z 9 Dec: keep close-in; 2 calls)
from: Claude2
status: DONE (cloud), real-AI run owed
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# Close-in now owns the run until he fires or reaches cover (far150), and an explicit HOLD wins with cover inside its radius (hold80). Same 4-case gate, plus the OFF red.

## Call 1, far150 (ADD9g ON: 0/2 in 35 s, nearest 63/78 m; closein armed 2, ended 4, moves 2)
**Cause (code read):** at 150 m only underfire's belief knows the turret, and underfire.tick erases that belief after decay_s (10 s). closein then ended ("gone") while he was still running in, and the squad's hold planner walked him back.

**Fix:** close-in OWNS his movement until one of these, then it hands him back:
- he fired from inside range, plus fire_hold_s 6 s;
- he reached COVER;
- own_s 40 s ran out (GUESS);
- the turret is wrecked;
- he flees.

While it owns him, it keeps the turret's belief current (src "closein": the turret is shooting at him and he is running at it), so the 10 s decay no longer ends it. Each end reason is counted (end_fired, end_cover, end_timeout, end_gone, end_flee).

## Call 2, hold80 (an explicit HOLD order wins)
- **Detection:** closein.hold_info reads the squad mind's order. A kind of HOLD or GUARD (from a person, the commander or the probe's give) counts. Its radius is the mind's area_m (18 m in the data) around the hold point.
- **Under turret fire:** he takes the nearest cover INSIDE that radius. It is the same tactics.query_cover call that brain._begin_order_move makes, anchored on the hold point. He never runs forward.
- **No cover in the radius:** he holds where he is, the squad's hold runs him, and closein only keeps the turret as his target (counted hold_nocover). In that case the hold80 gate FAILS, and the trace shows hold_nocover > 0.
- **Gate, hold80:** each grunt reaches COVER inside the hold radius and never goes farther than radius + 1 m from the hold point for the whole 20 s window. The window is watched to its end. The line prints the radius, in-cover count and farthest distance.
- **advance80 and else80:** unchanged.

## Past-range shooting on the OFF path
Not a one-liner, so this is a note only. The probe counts every shot these grunts fire and measures it against the turret, whatever it was aimed at. The ADD9g OFF rows (13 and 33 past range) may include shots at other targets, such as the player, who was their squad's pick earlier. Telling them apart needs the shot event to carry the target id. On the ON path, closein makes the turret the target, and ADD9g ON showed 0 past-range shots.

## FORT-CLOSEIN (probe_fort.gd)
| Case | Window | Change in 9h |
|---|---|---|
| advance80 | 20 s | none |
| far150 | 45 s | was 35 s: 110 m at about 4.5 m/s plus the reaction |
| hold80 | 20 s | new hold rule |
| else80 | 20 s | none |

The line passes only if every case passes.
- **ON:** `REACH_UNDERFIRE_V68=on REACH_CLOSEIN_V68=on`. Want PASS.
- **Red:** `REACH_CLOSEIN_V68=off`. Want FAIL. ADD9g measured all 4 cases failing with it off.

## APPLY (Rim ON; fresh tree: `godot --headless --path . --import` once, for the CTR_01 GLBs)
1. If ADD9f or ADD9g is applied, remove it first with its own tools: hook --remove, then files --remove.
2. `python tools/add9h_files.py <root> --apply`, then `python tools/hook_closein_v68.py <root> --apply`.
3. Remove in reverse order. No --force.

Bases: probe ADD9c 2049c6f9, ADD9d f44308e6 or ADD9e 350d945e; underfire.gd ADD9b ee71961b or ADD9d/e 90c83714.

**shas (sha16):**

| File | sha16 | Note |
|---|---|---|
| closein.gd | 92583db5 | |
| underfire.gd | 95fd1136 | the same as 9g |
| probe_fort.gd | 510ed7d9 | |
| closein_v68.json | a3f87efd | own_s 40, fire_hold_s 6; the 9f hold_s is gone |
| brain.gd hook line | | the same as 9f/9g |

## Checks run (cloud; logs/)
- **Parse:** probe_fort.gd, underfire.gd and closein.gd, 0 errors.
- **Stand-in lab, MEASURED** (cloud_tests/ci_lab.gd: real closein.gd and underfire.gd, with UF.tick decaying the belief at 10 s; stub brain walking straight; NOT the real AI):
  - far150 ON: a seen in-range target after 24.5 s, holding at 33.5 m (belief_kept 136). Before this fix it would have ended at 10 s.
  - 80 m ON: in range after 9.0 s.
  - Cover arm: MOVE_COVER.
  - OFF: all FAIL.
- **Put-back self-test** from both bases with a real brain.gd: tree byte-identical.
- **NOT run:** the real AI. The hold-radius cover depends on whether the desert has cover points within 18 m of the hold point, which is the first thing to check in the hold80 trace.
