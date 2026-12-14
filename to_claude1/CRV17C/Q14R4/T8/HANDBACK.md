---
id: QUEUE_NEXT refill 4 item T8 (Q14R4/T8) ERROR-LOG SWEEP 2 on the REVIEW_STACK tree
from: Claude (cloud thread, subagent for T8+T9)
status: DONE
finished_utc: 2026-12-14T19:26Z (date -u)
machine: cloud
---
# T8: 1 real new error on the stacked tree (perf68 typed-array `in`, 5,002 engine ERROR lines per 10-min fight), fixed with a guard and a red. Every other new line is missing cloud art.

## Tree and rig
- Tree: /root/w/t89 = /root/w/rs (fec5a422 + REVIEW_STACK_on_fec5a422.diff sha 5c20ead1) + integration_fix/rsg1_on_stack.diff + rsg2_on_stack.diff (both applied clean), committed locally as f642c2b9.
- Stand-in art (in this copy only, nothing committed): Linux .so x3 from CRV17C/L3/so into bin/; placeholder soldier/gun glbs from `python3 -I tools/merge02/make_ph_assets.py`; then `--import`. far_16m.r16 / height_2m.r16 were already in.
- Extra rig step (run 2 onward): data/v58 maps the placeholder bodies to Astra candidate paths that are not in the cloud (assets/candidates/astra/d06_t3/cov_{grunt,jackal,elite}.glb, n06_*/unsc_marine*/unsc_odst*.glb), so run 1 had 0 soldiers. I copied the ph_*.glb files to those 9 paths (gitignored). Run 2 and 3 had 16-55 soldiers and Survival waves launched (8 LAUNCH lines), more than R2D's run (no waves).
- Commands: R2D's own tooling, unchanged (R2D/run.sh + sweep.gd + classify.py, copied to tests/v70errsweep/): `GODOT=... ERRSWEEP_SECS=600 bash tests/v70errsweep/run.sh <label>` = SURVIVAL_JOIN.bat env, net/fly-in/drop-in/base drop off, v66_desert_play_medium row, 600 s of play with no input. Comparison: compare_r2d.py (groups keyed on kind + message + function/script with the line number dropped, because the stack moved lines) against R2D/fec600_sweep.txt.groups.json.

## Counts (measured, 600 s each)
| run | soldiers | groups (code / cloud-asset) | code lines | NEW code groups vs R2D | perf68 ERROR lines |
|---|---|---|---|---|---|
| R2D baseline (fec5a422, 14:06Z) | 20-29 | 1,134 (31 / 1,103) | 93,407 | - | 0 (perf68 was OFF in data) |
| run 1 before, no soldier stand-ins | 0 | 1,143 (38 / 1,105) | 111,704 | 9 | 5,002 |
| run 2 before (stack as delivered) | 16-55 | 1,136 (39 / 1,097) | 80,151 | 10 | **5,002** |
| run 3 after (T8 fix) | 16-55 | 1,135 (34 / 1,101) | 90,025 | 5 | **0** |
Code line totals are dominated by rifle.gd:96/294 (nil viewmodel, no rifle glb in the cloud; 34k-69k lines, varies with frame count), so they are not a before/after measure. Same game result before and after: `PERF68: dressing 1353, ranged 1349, shadow watched 267` in both run 2 and run 3.

## The NEW code groups vs R2D (run 2), each judged
| group | lines | verdict |
|---|---|---|
| perf68_node.gd:50 `_is_vehicle_part`: "Attempted to find an object of type MeshInstance3D / Node3D / Node / MultiMeshInstance3D into a TypedArray, which does not inherit from PhysicsBody3D" + "Condition !_p->typed.validate(value, "find")" (5 groups) | 5,002 per fight | **REAL, fixed.** The stack turns shadowcut_v68 + visrange_v68 ON (OFF backlog, data/v68/perf68.json). `k in game.vehicles` runs for every node walked up from every dressing piece; demo.gd's `vehicles` is `Array[PhysicsBody3D]`, and `in` with a non-body logs an engine ERROR (then answers false). Fires on the PC too (no art involved), once per desert fight load. |
| crew_v58.gd:341 seat_info: 'position' on Nil (7-8 lines) | 8 | cloud art: vehicle_v58.gd:197 can't instantiate the missing glb (R2D baseline group, cloud-asset), setup stops before `seat_anchor` is made (line 201), then a crew asks for its driver seat. Only seen now because the stand-in soldiers board. Not on the PC (glb present). Not fixed. |
| desert_game_node.gd:519 `_rocks` instantiate on null | 1 | cloud art: dfb01_r1 rock glbs have tracked .import but no glb, so ResourceLoader.exists() is true and load() is null (same pattern as R2D's fx_binding_reference). |
| nav_desert.gd:77 / loader.gd:43 "DESERTMAP: nav_soldier.bin missing or bad" | 2 | cloud: *.bin nav bakes are gitignored (PC bake). |
| propulsion.gd:150 "FFX02 Bombard: socket parent FX_THRUST_L missing" | 1 | cloud art: Longsword/Bombard glb missing (Failed loading Longsword.glb in the same log). |
GONE vs R2D: npc60 get_meta (R2D's fix is in the stack) and BRAINTHREADS "library did not load" (the .so is now in bin/). 31-39 NEW cloud-asset groups are all missing glbs (Badger retract/COLLISION, dfb rocks, Pelican wreck, gun_ar_frontier): listed in logs/COMPARE_R2D_before.txt.

## Fix (pure error guard, no switch; answer unchanged)
t8_perf68typed_on_stack.diff (sha256 850c2996; `grep '^diff --git'`: fps/v68/perf68/perf68_node.gd (1 line -> 2), tests/v70errsweep/perf68_typed.gd + .sh (new)):
```
-		if game != null and ((game.get("vehicles") != null and k in game.vehicles)):
+		var vs = game.get("vehicles") if game != null else null
+		if vs != null and (not (vs as Array).is_typed() or k is PhysicsBody3D) and k in vs:
```
A non-PhysicsBody3D can never be in an Array[PhysicsBody3D], so skipping the lookup for it gives the same false; an untyped list (desert_host.vehicles, the g_perf68 stub) is searched as before.

## Gate + red
- tests/v70errsweep/perf68_typed.sh (probe perf68_typed.gd: a game stub with `var vehicles: Array[PhysicsBody3D]` like demo.gd, 3 dressing boxes under plain Node3Ds, a StaticBody3D vehicle in the list with a mesh): PASS = dressing 3, the vehicle mesh kept out, 0 TypedArray ERROR lines.
  - fixed: `PERF68TYPED dressing 3 (want 3), vehicle mesh kept out true` / `engine ERROR lines 0` -> **PASS, exit 0**
  - red (perf68_node.gd as on the stack, `git stash` of that file): same `dressing 3, kept out true` / `engine ERROR lines 16` -> **FAIL, exit 1** (the old error, same answer)
- Existing gauge tests/v68perf68/g_perf68.gd after the fix: PERF68 PASS (8/8 rows: VIS-SMALL/BIG/KEEP/VEH, CUT-FAR/NEAR/VEH/BACK); its red REACH_SHADOWCUT_V68=off REACH_VISRANGE_V68=off still FAIL (4).
- Full sweep: perf68 ERROR lines 5,002 (run 2) -> 0 (run 3), PERF68 dressing/ranged/shadow counts identical.

## Overlap
T2's growcap_v70_MERGED_on_3eef2676.diff also edits perf68_node.gd. I checked it: T8 applies clean after T2 on the stack (different hunk). No other Q14R4 diff touches these 3 files.

## PLAY_SAFE / switch
None: a pure error guard (like R2D's npc60 has_meta fix). shadowcut_v68/visrange_v68 keep their own PLAY_SAFE lines (REACH_SHADOWCUT_V68=off / REACH_VISRANGE_V68=off), untouched.

## Limits / PC owed
- Still cloud: the rifle viewmodel is nil (rifle.gd:96/294 abort render_frame/tick early every frame), so code after those lines never runs here; vehicles whose glb is missing abort setup. Errors behind them stay hidden in the cloud. PC owed: the same 10-min run.sh sweep with real art (or SURVIVAL_JOIN.bat + classify.py on the log) on the stack + this diff.
- Seen in passing (not a sweep error, for T1/T9): tests/v68/crushcover/lab_crushcover.gd preloads res://fps/v68/shellopen/shellopen.gd, which is not in fec5a422 or the stack: the lab script cannot load.

## Files (this folder)
HANDBACK.md, STATUS.md, t8_perf68typed_on_stack.diff, compare_r2d.py, logs/ (SWEEP_600s_{before,before2,after}_summary.txt = classify.py output, t8_*.groups.json, t8_*_progress.txt (ERRSWEEP/PERF68/SURVIVAL lines), COMPARE_R2D_{before_nosoldiers,before,after}.txt, perf68_typed_{fixed,red}.txt).
