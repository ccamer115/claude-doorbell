# sightnative_v68 v1.1: soldier sight checks in C++ (+ hearnative_v68, the footstep-hearing scan)

Fiction: Project Reach is a video game. C++ lane item (Costa, 9 Dec 2026). Built 9 Dec 2026 by a cloud thread from the V68 fold tree text
(`Experiments\x_v68fold2_2026-12-07\source`, read 9 Dec ~01:45Z), same build and binding pattern as `Experiments\v66_lane_CPPSOLDIER\native`.
**Built and unit-tested, not run in the game yet.** Both Windows DLLs were cross-built in the cloud with the PC's exact toolchain versions
(llvm-mingw 20261117, godot-cpp c83a651, the PC's Godot 4.7.2 extension_api.json). The same C++ built for Linux passed a same-answer unit
test in Godot 4.7.2 headless (below). Both switches ship OFF.

## What it does
- **sightnative_v68** (data `data/v68/sightnative.json`, OFF; env `REACH_SIGHTNATIVE_V68=on|off` wins): `brain._perceive` checks up to 8 nearest
  enemies a think. Today each one is a GDScript `_can_see` call: range and view-cone math, then up to 2 physics rays, each making a new
  `PhysicsRayQueryParameters3D` and a result Dictionary. With the switch on, the plain soldiers in that list go to C++ in ONE call: the same
  range/cone math, the same ray budget (`d.ray_budget`, 2 a check, the cached sight when it is spent), the same rays (mask `MASK_LOS`, chest
  then head), counted into `d.stats.los_rays`. The C++ reuses one ray query object.
- **Anything that is not a plain soldier stays in GDScript, at its own place in the order:** the player and his seat, LAN proxies, NPC craft
  (amalair_v68), **fortress turrets (Claude 2's fortturret_v68 / CS1)** and soldiers riding a vehicle. Those go through `brain._can_see`
  exactly as before, so every special rule inside it and its order stay untouched (e.g. the 90 m range test before the turret's `ft_sees`
  exception). The C++ pass stops at such a target, GDScript handles it, and the pass resumes after it with the budget as it then stands.
- **hearnative_v68** (OFF; env `REACH_HEARNATIVE_V68`): the extra item. The footstep-hearing loop scans every enemy on every think
  (two position reads and a distance in GDScript each). With it on, C++ reads the positions natively and returns only the enemies within
  `feet_m` (+1 cm). The loop's original test still runs on those, so the answers are the same by construction.
- Its own small library `res://bin/reach_sight.gdextension` (class `ReachSight`). `reach_soldier` and `cppsoldier_v66` are not touched.
- Switch on + library missing = one loud error (`SIGHTNATIVE ERROR`), then the GDScript path.

## Files
- New: `fps/v68/sightnative/sightnative.gd`, `data/v68/sightnative.json`, `tests/v68sight/sight_same.gd`,
  `bin/reach_sight.gdextension`, `bin/reach_sight.windows.template_{debug,release}.x86_64.dll`.
- Hooks: 5 anchored edits in `fps/merge02/brain.gd` (preload, begin before the check loop, the `vis =` line, end after the loop, the feet loop).
  Every hook does nothing while both switches are OFF.
- `native/` = C++ source + SConstruct + build.sh (rebuild only if src changes). `cloud_unit/` = the Linux unit test and its stubs (record only).

## Apply
```
python -I tools\patch_sightnative_v68.py <V68 source dir> --check     # 5 anchors must each match once
python -I tools\patch_sightnative_v68.py <V68 source dir>             # backs up brain.gd, hooks it, copies files\, adds the extension line
python -I tools\patch_sightnative_v68.py <V68 source dir> --revert    # put back (brain.gd byte-identical, files and extension line removed)
```
**The cut must ship the line `res://bin/reach_sight.gdextension` in `.godot\extension_list.cfg`** (carry the line, or run one import pass
`godot --headless --editor --quit` and check the line is there). Without it Godot never loads the library and quietly runs the GDScript
fallback (SPREADPAIRS, 9 Dec). The patcher adds the line (creating the file if needed) and fails if it is not there after; both runners
refuse to run (EXTLIST: FAIL) without it; the probes also go red on `SIGHTNATIVE ERROR` / native calls 0.

## Checks (values only, no timing: fine while the PC is busy)
1. **OFF = before:** the V68 `--core` gate with both switches off: nothing may move.
2. **Probe** (watchdog per arm, HUNG rows move on):
   `python -I tools\run_sight_probe.py <godot exe> <source dir> --n=200 --secs=60 --close=60 --out=sightprobe.json`
   Arms: OFF, OFF2 (determinism control), ON, SHADOW, RED-CONE, RED-CONEON, RED-HEAR (v1.1: RED-CONEON replaced RED-HEAD as the live-path
   gameplay red; RED-HEAD is info only, it bites only where low cover blocks the chest ray but not the head ray, and the 9 Dec desert probe had none). Gates: OFF==OFF2 digest; ON digest == OFF (same fight);
   SHADOW `SIGHTNATIVE-SAME: PASS` (0 diffs, >=500 answers and >=100 budget compares); each red fails once; non-soldier `_can_see` calls equal
   ON vs OFF; no `SIGHTNATIVE ERROR`. It prints the BEFORE (OFF) and AFTER (ON) per-tick work.
3. **Turret row (v1.1):** the desert skirmish places no turret near the fight (9 Dec: nonsoldier 0 in all arms, parked). After ADD7b, run the
   turret probe that puts Amalgam soldiers inside 90 m of a fortress turret through the new runner (the module prints its own counters there via
   `REACH_SIGHTNATIVE_REPORT_S`):
   `python -I tools\run_sight_turret.py <godot exe> <source> --script=res://<turret probe>.gd --env="REACH_FORTTURRET_V68=on;REACH_CORNERSOCKET_V68=on" --report_s=10`
   Gates: OFF nonsoldier > 0 (else VOID), ON == OFF, SHADOW 0 diffs, library loaded; FORT lines OFF vs ON shown as info.
   v1.1 changed `fps/v68/sightnative/sightnative.gd` (report line only): copy it over the applied tree's copy, or --revert and re-apply.
4. **AIBUDGET rerun** (standing rule) in the next quiet window, switch on vs off with the V66final control in the same hold.

## Cloud unit result (Linux build of the same C++, Godot 4.7.2 headless, 9 Dec)
`SIGHTUNIT: PASS` 3,517 random scenes (walls, crouching soldiers, turrets, riders, budgets 64 down to -2, cached sight): 17,455 answers,
0 differ, 0 ray-budget/ray-count differences, hearing 0 dropped; 14,038 soldier checks went through 4,853 native calls; 3,417 non-soldier
checks went through `_can_see`. Reds: `cone` FAIL (315 differ), `nohead` FAIL (233 budget/ray differ), `hear_half` FAIL (9,951 dropped).
Not proven by this: Windows float math against the shipped engine (the SHADOW arm on the PC checks that).

## PC probe 9 Dec (v1, x_pcbatch, contended with soldiertier, values only)
All gates PASS except RED-HEAD: determinism, ON digest == OFF, shadow 0 / 270,112 diffs, cone red 15,126 diffs, hear_half red 12,191 dropped,
non-soldier on == off, library loaded. Cost per tick: GDScript _can_see 76.28 -> 0 (9.54 native calls); hearing GDScript iterations 688.32 -> 5.37.
RED-HEAD digest (which includes los_rays) equalled OFF: no chest ray was blocked in that fight, so the head ray never ran. Not a native fault.

## Gaps
- Gathering each candidate's chest and head points is still GDScript (the same functions `_can_see` uses). That keeps them exact, and it is
  the next thing to move if the probe shows sight is still high.
- The ray budget (64 rays a tick) is unchanged on purpose (gameplay). With cheaper rays it could be raised later: that is a gameplay call for Costa.
- Turret row needs CS1 add7 (today `_can_see` is never called on a turret, Claude 2 is fixing it). The routing already sends turrets to `_can_see`.
