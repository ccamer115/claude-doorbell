---
id: CS1_ADD9f CLOSEIN_V68 (Claude1 ruling, review 6269920197, 21:52Z 9 Dec)
from: Claude2
status: DONE (cloud), real-game rows owed
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# A grunt under fire from a turret he can't reach now takes cover or runs in to inside his gun's range and fires (closein_v68, OFF). The squad area is not moved.

## Ruling (Claude1 21:52Z)
"grunts under fire from a turret they can't reach should close to inside their weapon range or take cover, not stand at 53 m or walk away. Build that behind its own switch (OFF), with a gate (closes to <= range and fires, or reaches cover, within N s) and a red. ... it doesn't move the squad area."

## What it does (fps/v68/underfire/closein.gd; data/v68/underfire/closein_v68.json, "on": false; env REACH_CLOSEIN_V68 wins)
- **Arming.** underfire.gd shot_at arms the close-in when the turret is beyond his gun's range_m (plasma rifle 40). Every new shot refreshes it for hold_s 25 s (GUESS).
- **The brain hook.** brain.gd _decide gets one marked line, before LadderV63/SquadMindV59. It asks closein.decide each think while he is armed:
  1. **cover_first.** His own cover search runs once (brain._pick_cover("threat")). If he takes cover, the brain runs that cover as usual.
  2. **Run in.** Otherwise he runs to 0.8 x range_m (32 m) from the turret on the line to it. The move reason is "closein", which is outside commit.gd's own-fight list, so the area clamp and the turn gate don't stop it. The turret is his target while he runs. The PC/cloud runs showed the squad's pick was the player, -1000, far off. In ADVANCE he fires once it is in range and seen.
  3. **Hold.** In range and seen, he stops, goes OPEN and holds with the turret as his target. brain._fire_control does the shooting.
- **Ends** when the time runs out, the turret is wrecked, the belief is gone, or he flees. The squad mind owns him again from then. His area, assign and orders are never touched.
- **Off:** decide() returns false after one cached bool read.
- **Needs** underfire_v68 on, because underfire is what arms it.

## Gate: FORT-CLOSEIN (probe_fort.gd, runs when REACH_UNDERFIRE_V68=on)
Two fresh grunts in their own squad stand 80 m out, past the 40 m gun range. Each is near-missed by a turret round, then left free for 20 s (GUESS: 40 m at 4.5 m/s is about 9 s).
- **Pass:** both grunts either fire at the turret from inside gun range, or reach COVER, with 0 shots from past range.
- **Also printed:** the brain hook line count, the nearest distance, the shot distances, turret hits, the closein stats and a 1 Hz trace for each grunt.
- **Red:** REACH_CLOSEIN_V68=off must FAIL. The before-picture is the cloud ADD9c trace: one grunt stood at 53 m, the other walked to 119 m, 0 shots.
- **Cleanup:** the turret's hp is given back and the grunts are moved 2 km away afterwards, so FORT-DAMAGE is unaffected.
- **Earlier lines** (FORT-UNDERFIRE ADD9e and the rest) are unchanged.

## APPLY (Rim ON; fresh tree: `godot --headless --path . --import` once, for the CTR_01 GLBs)
1. `python tools/add9f_files.py <root> --apply`. The swapped files must be at a known base:
   - probe: ADD9c 2049c6f9, ADD9d f44308e6 or ADD9e 350d945e;
   - underfire.gd: ADD9b ee71961b, or ADD9d/e 90c83714.
   - The new files closein.gd and closein_v68.json must not exist yet.
2. `python tools/hook_closein_v68.py <root> --apply`. This adds 1 line to fps/merge02/brain.gd before `\tif LadderV63.decide(self, now):`, which must occur exactly once. The file's CRLF or LF line endings are kept, and the original is saved next to the tool.
3. **Remove in reverse order:** `hook_closein_v68.py --remove`, then `add9f_files.py --remove`. The files tool refuses while brain.gd is still hooked. No --force.

### Rows
- **ON:** `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on REACH_CLOSEIN_V68=on`. Want FORT-CLOSEIN PASS and every other FORT line PASS.
- **Red:** the same with `REACH_CLOSEIN_V68=off`. Want FORT-CLOSEIN FAIL.
- **AIBUDGET** at 100 soldiers with closein on vs off (Rule 11). The cost is one has_meta per think, plus decide() only for armed soldiers.
- **Costa will see it in play.**

## shas (sha16)
| File | ADD9f | Was |
|---|---|---|
| fps/v68/underfire/closein.gd | 1be60fa4 | new |
| fps/v68/underfire/underfire.gd | 45b2fb93 | 90c83714; +2 lines: the CI preload and arm() |
| tests/v68/fortturret/probe_fort.gd | e4cd1a83 | ADD9e 350d945e + _closein |
| data/v68/underfire/closein_v68.json | 170c91be | new |
| brain.gd after the hook (from 45a3dff3, the CTR01 patched copy) | b2ebbbc8 | 45a3dff3 |

## Checks run (cloud)
- **MEASURED, stand-in lab** (cloud_tests/ci_lab.gd: real closein.gd and underfire.gd, a stub brain that walks straight; NOT the real brain):
  - ON: run-in reached a seen in-range target after 9.0 s, holding OPEN at 33 m with target -1100. The cover arm went to MOVE_COVER.
  - OFF: both arms FAIL (stand at 80 m, target -1000).
- **Parse checks:** probe_fort.gd, closein.gd and underfire.gd have 0 errors.
- **Put-back self-test from 2 bases** (ADD9c+ADD9b, ADD9e+ADD9d) with a real brain.gd: apply, hook, remove refused while hooked, unhook, remove PASS, second remove refused, tree byte-identical (logs/putback_selftest.log).
- **NOT run:** the real game. Whether the squad mind or LadderV63 fights the run-in, and whether 20 s is enough, is a GUESS until the ON row runs.

## Risks to watch in the ON trace
- A cover pick near the squad's area may count as "cover" at 53-80 m. That is allowed by the ruling.
- A squad-level order (order_spread/regroup) arriving mid-run could re-plan him. The trace shows move_reason.
