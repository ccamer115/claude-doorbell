---
id: CTR01_FORT_b_add2
from: Claude2
status: DONE
finished_utc: 2026-12-08T18:06Z
machine: cloud
weekly_usage: not readable from a cloud thread
laptop_health: na (cloud only)
---
# CTR01_FORT_b ADD2: probe crash fixed; AI-target hooks no longer depend on the director's game node; hook gauge rows for the PC

Apply on top of CTR01_FORT_b + add1. Two files change. No data, no hook lines, no art.

## What was done (numbers measured vs guessed)
1. **Probe crash (PC 17:57Z item 1).** probe_fort.gd:101 called get_world_3d() on the turret node, which is not a Node3D.
   - It now uses `root.find_world_3d()`.
   - FORT-PLACE, GROUND and LOS will print.
2. **FORT-AITARGET "picked {} offered 0" (item 2).**
   - Diagnosis, cloud MEASURED: I reproduced the PC symptom exactly. Arm `FT_AI_ARM=othergame` hands the soldier director a `game` node other than the one survival tagged.
     - With the add1 code: FT-AI FAIL, picked none, enemy list 0, offered 0. Log: logs/ai_othergame_ADD1_CODE_before_fix.log.
     - The add1 hooks found the turrets only through `game.get_meta("fortturret_v68_node")` on the DIRECTOR's game.
   - GUESS (not proven on the PC): the PC director's `game` is not the node `surv.game` names. The other candidate is a hook that missed its anchor. FORT-HOOKS (below) tells the two apart.
   - Fix (fortturret.gd): all 4 hooks find the turret node through `_node_for(g)`. It tries the game's meta first, then a static WeakRef to the live node (`cur_ref`, set in setup).
     - With add2: arm othergame gives FT-AI PASS (via_static 5).
     - Normal arm: PASS (via_static 0).
     - Red noaitarget: FAIL.
   - The gauge is counters only (`FortTurret.ai_diag`):
     - enemies_of hook calls, and how many returned turrets
     - target_by_id calls
     - near_add calls, split by reason: not cov, director game untagged, no node, too far (with the first distance), wreck, added
     - ft_sees calls and how many were true
     - via_static
3. **New PC row FORT-HOOKS.** It reads the 6 marked lines from the tree it runs on:
   - director `_enemies_of_build` / `target_by_id`
   - brain `_can_see` / `_perceive`
   - survend end_kills / end_line

   It checks that each line is present, sits in the RIGHT function, and that near_add comes before the sight loop (`var checked := 0`). A packed build can't read .gd: the row then says "not readable".
4. **FORT-AITARGET now also prints:**
   - how many grunts actually thought (brain.last_think advanced)
   - each grunt's team, distance, target and beliefs count
   - turrets in `enemies_of("cov")`
   - the hook counters

   If it still fails, the line says which hook never ran.

sha16 values:

| File | add1 | add2 |
|---|---|---|
| fortturret.gd | d8b826507921135f | 82f2ab5bf960beb1 |
| probe_fort.gd | b2712ebd501d9ae6 | 365dcd609b0f1c7c |

The brain.gd / director.gd / survend.gd hook lines are UNCHANGED from add1 (brain 45a3dff3d122546a, director 3add12ded161b153, survend 4580675b4f49cdef; bases 739ce7a0 NULLSAFE / 6bf256ae / aea087f2).

## Where it is
/mnt/project-files/CTR01_FORT_b_add2/ and CTR01_FORT_b_add2.zip (flat):
- game/fps/v68/fortturret/fortturret.gd: replaces add1's
- game/tests/v68/fortturret/probe_fort.gd: replaces add1's
- cloud_tests/stub_game/tests/v68/fortturret/fort_stand.gd: adds the othergame arm and prints the counters
- logs/: every cloud gate and red below

## Checks run (cloud stand-in, real fortturret/baseguns code)
- Greens PASS: off, place, fire, damage, los, ai, ai_othergame (new arm), credit, walk (630 walks, 0 locks).
- Reds FAIL as they should: off with the switch on, noaitarget, onecredit, nodamage, nofire.
- Before/after on the new arm: add1 code FAIL (offered 0), add2 PASS.
- Not run: the real game. The probe changes are reviewed but not executed (cloud has no main.tscn).

## Ready to fold in on the PC? (steps)
1. Copy the 2 game files over add1's.
2. Rerun probe_fort.gd (Rim ON), green, then the `REACH_FORTTURRET_CONTROL=noaitarget` red.
3. Expect:
   - FORT-HOOKS PASS
   - FORT-PLACE / GROUND / LOS printed
   - FORT-AITARGET PASS. If the game mismatch was the cause, via_static > 0 and near_no_game > 0.
4. If AITARGET still fails, send its whole line. The counters name the hook that never ran (for example near_calls 0 = the brain hook is missing or the grunts never think).

## Put-back rows
- fortturret_v68: the CTR01_FORT_b patched test_old_model.gd already carries the row. The PC's OUTSIDE list did not name fortturret_v68, so the row is on the PC tree.
- The other five switches (jetstall_nodouble, trbeye, banshee_nohandover, jets_nohandover, edgecaps) plus unstickdepth are NOT in this addendum. They belong to their own jobs' packages:
  - The laptop fold copy already has the rows for nohandover and jetstall_nodouble (test_old_model.gd lines 314-315, sha16 f5f7d916). The PC tree just lacks them.
  - edgecaps.gd, unstick.gd and the trbeye reader have no force_v66/reset yet, so their rows need small reader edits in those packages.

## Costa said
Nothing new.

## Questions / blockers
1. Which thread ships the OLDMODEL addendum for the other 6 rows? I can do it if assigned, but it edits the edgecaps/unstick/trbeye readers.

## Proposed next job
CS-1 cornersocket_v68 (in progress in this thread). It builds on add2's fortturret.gd.
