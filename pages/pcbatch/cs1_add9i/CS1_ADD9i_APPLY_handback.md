---
id: CS1_ADD9i CLOSEIN_V68 (Claude1 review 6270954368, 23:12Z 9 Dec, 2 rulings)
from: Claude2
status: DONE (cloud), real-AI run owed
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# hold80: an explicit HOLD now keeps them inside its radius (cover there, or hold there), and they never close in. far150 is an info row.

## Ruling 1: an explicit HOLD wins
**Cause of the ADD9h FAIL (code read, matches the counters):**
- With no cover in the radius, closein returned false (hold_nocover 50).
- It had already made the turret his target, so the brain's own open fight ran him at it.
- The hold was also re-read on every think and flickered off. That is why held_thinks was 46: the close-in branch ran on those thinks.
- End result: 47 m from the hold point, with a radius of 12 m.

**Fix (closein.gd):**
- The hold is latched when the mark starts and kept for the life of the mark.
- With no cover inside the radius, close-in OWNS him for the mark. If he is outside the radius, it brings him back inside. Otherwise he stands (OPEN) where he is.
- The turret is not forced as his target, so the brain fires only at what is in range and seen.
- It prints once per soldier: `CLOSEIN no cover inside the hold radius (<r> m round <at>) for soldier <id>: he holds inside it`. It is counted as hold_nocover, with hold_back and hold_thinks alongside.

**Gate (hold80):**
- Each grunt passes on "in cover inside the radius OR held inside it", and never farther than radius + 1 m from the hold point over the full 20 s.
- The line prints the radius, the in-cover and held counts, the farthest distances, and "NO COVER inside the hold radius for N of 2" when it applies.
- **Note:** with close-in OFF, hold80 may now pass too, because the squad's own hold keeps them in. That makes hold80 a regression guard for "close-in must not break a hold". The OFF red bites on advance80 and else80, which failed OFF in both the 9g and 9h runs.

## Ruling 2: far150 is info only
- far150 is no longer gated. It is printed as `far150 INFO (not gated)`.
- **Does close-in buy anything there?** Very little in time: 38 s ON against 42.7 s OFF, measured by Claude1. Its one real effect is that the turret is his target while he runs, so he doesn't drift to the player's position.
- The real wins are advance80 and else80. With close-in OFF they fired past range, or only 1 of 2 fired. With it ON, both fired from about 39 m in about 14 s, with 0 shots past range.

## FORT-CLOSEIN after 9i
The line PASSES when advance80, hold80 and else80 all PASS. far150 is printed only.
- **ON:** `REACH_UNDERFIRE_V68=on REACH_CLOSEIN_V68=on`. Want PASS.
- **Red:** `REACH_CLOSEIN_V68=off`. Want FAIL, on advance80 and else80.

## APPLY (Rim ON; fresh tree: `godot --headless --path . --import` once, for the CTR_01 GLBs)
1. If ADD9f, 9g or 9h is applied, remove it first with its own tools: hook --remove, then files --remove.
2. `python tools/add9i_files.py <root> --apply`, then `python tools/hook_closein_v68.py <root> --apply`.
3. Remove in reverse order. No --force.

Bases are the same as 9h.

**shas (sha16):**

| File | sha16 | Note |
|---|---|---|
| closein.gd | 386afd79 | |
| probe_fort.gd | de1a32d3 | |
| underfire.gd | 95fd1136 | unchanged |
| closein_v68.json | a3f87efd | unchanged |
| brain.gd hook line | | unchanged |

## Checks run (cloud; logs/)
- **Parse:** probe_fort.gd, underfire.gd and closein.gd, 0 errors.
- **Stand-in lab, MEASURED** (cloud_tests/ci_lab.gd plus mind_stub.gd: real closein.gd and underfire.gd; the stub brain's own fight runs at its target whenever close-in lets go; NOT the real AI):
  - ON hold80 (HOLD at the spawn, radius 12, no cover): farthest 0.0 m, and the no-cover line printed.
  - ON advance (80 m): in range at 9.0 s.
  - ON far150: in range at 24.5 s.
  - ON cover arm: MOVE_COVER.
  - OFF: advance, far150 and cover arm FAIL. hold80 passes, because the stub's hold doesn't move him.
- **Put-back self-test** from the ADD9c and ADD9e bases with a real brain.gd: tree byte-identical.
- **NOT run:** the real AI.
