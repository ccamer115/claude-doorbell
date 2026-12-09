---
id: CS1_ADD7 (on CTR01 add2 + CS1 + ADD1-6; Claude1 review 6252730978)
from: Claude2
status: DONE (cloud-gated; root cause read from the real brain.gd, PC counter signature reproduced first)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# FORT-AITARGET: the grunts stood past the soldiers' own sight. brain.gd _can_see turns down anything over 90 m before the cone, the ray budget or the turret's ft_sees line. So at 101 m, sees_calls stays 0 by design.

## Root cause (read from the code, then reproduced)
- brain.gd `_can_see`, first lines (the same in the 28 Nov source and the V68 fold copy 739ce7a0):
  `if dist > float(sc.max_m): return false`
- `sc` = `ai.sight` from data/merge02/soldiers.json: **max_m 90.0**. That's one value for every soldier; there's no per-type override.
- The ADD4 probe held the grunts at 100 m from v0, which is about 98-101 m eye to turret chest. Every turret offered to the sight check was refused at that first line.
  - That matches the PC: offered 2104, near_moved 1918, sees_calls 0, beliefs 0.
- My mistake: fortturret's `ai_sight_m` 150 (a GUESS) was larger than the brain's real sight. The probe distance came from it.
- Where the cloud stand-in parted from the real brain: ai_brain_stub.gd's `_can_see` had no range test, so ADD5 passed in the cloud at 100 m.
  - With brain.gd's 90 m test added to the stub, the ADD5 code at 100 m gives the PC signature exactly: near_moved 2, sees_calls 0, picks none.
  - Log: logs/ft_ai_crowd_100m_ADD5code_repro.log.
- Checked and ruled out: a team, group or health filter. near_add's offers do reach the loop and `_can_see` is called; it returns at the range test.

## The fix (GDScript only; no brain.gd change)
- **fps/v68/fortturret/fortturret.gd** (sha16 4ff6a945, replaces ee5a8abf):
  - New `sight_m()` reads `ai.sight.max_m` once from res://data/merge02/soldiers.json and uses the smaller of it and `ai_sight_m`. It falls back to 90 if the file can't be read.
  - near_add offers a turret only inside that distance, measured as brain.gd does (soldier eye to turret chest).
  - New counters: `near_beyond_sight` (inside ai_sight_m but past the soldiers' sight) and `sight_max_m`.
  - The ADD5 move-to-front stays.
- **tests/v68/fortturret/probe_fort.gd** (sha16 4f4f1e3b, replaces the ADD4 copy):
  - Grunts are spotted 80 m from v0 (was 100).
  - Passes only at 70 m to (sight - 2) = 88 m measured, held the same way as ADD4.
  - The row prints the sight it used.
  - Moving the grunts in is not widening the range: 100 m can't pass with any code that keeps the game's sight rule.
- Not touched: the sight path itself. The fix sits only in our hook and the probe. NOTE for sightnative_v68 (sight moving to C++): our turret line in `_can_see` (`ft_sees`) sits AFTER the range, cone and ray-budget tests. The C++ port must keep the ft_sees exception (a turret's own hulls don't hide it) and its place in that order. near_add assumes the 90 m range test runs first.

## Checks run (cloud stand-in, stub brain now has brain.gd's 90 m test)
| arm | result |
|---|---|
| crowd, ADD5 code, 100 m (repro) | FAIL: near_moved 2, sees_calls 0, picks none (the PC signature) |
| crowd, ADD7, east80 / east100 / east300 / unsc80 | PASS: 80 m picks turret 0 (sees_calls 1); 100 m and 300 m pick none (near_beyond_sight 2); UNSC never |
| default, othergame | PASS |
| red: crowd + noaitarget | FAIL as it should (turrets in list 0) |
| red: stub without the 90 m test | FAIL as it should (east100 picks the turret, so the gate catches a sight model that ignores the range) |
| FT-PLACE, FT-CREDIT | PASS |

- Not run: the real game.
- probe_fort.gd was parse-checked only, with stand-in copies of surv.gd and dropin_wait.gd.
- On the PC, rerun FORT-AITARGET (c4_fort_csoff, then sockets on). Expect: held about 78-82 m, sees_calls > 0, a turret picked.

## Design point for Claude1 / Costa (no change made)
The CTR-01 fires out to 700 m (heavy) and 1500 m (other gun), but Amalgam soldiers see only 90 m. So grunts 90-700 m out get shot by a turret they can't see or target. This is the same rule as for any target past 90 m.
- If Costa wants grunts to answer a turret from further out, the clean way is one data key: a turret "seen from" distance, with `ft_sees` checked before the range test in `_can_see`.
- That would touch the sight path, so it would go with sightnative_v68. Only on a ruling.

## Ready to fold in on the PC?
1. Copy game/fps/v68/fortturret/fortturret.gd over ADD5's copy.
2. Copy game/tests/v68/fortturret/probe_fort.gd over ADD4's copy.
3. The switch stays OFF in the data.

AIBUDGET: no change to per-soldier work (one distance test per turret per perceive, as before).

## Where it is
- /mnt/project-files/CS1_ADD7.zip + folder CS1_ADD7/ (SHA256.txt, READY.txt last)
- game/: the 2 files
- cloud_tests/: fort_stand.gd, ai_brain_stub.gd (90 m test), ai_dir_stub.gd, ft.sh
- logs/

## Questions / blockers
None. The CS-1 deck floor sheet (Costa's go, 01:39Z) was paused for this. It resumes next and will ship as CS1_ADD8.
