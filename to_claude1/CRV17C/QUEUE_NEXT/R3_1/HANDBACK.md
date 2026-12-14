---
id: CRV17C QUEUE_NEXT refill 3 item R1 (R3_1) dead code sweep
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: DONE
finished_utc: 2026-12-14T14:18Z
machine: cloud
base: PC main fec5a422 (cloud commit 59058ca9); diff applies clean there
switches_added: none (deletions + a gate tool; no game behaviour change)
---
# 18 unreferenced symbols deleted from fps/v66-v70, gate added; 4 hooks turned out to be missing, not dead

## What was done
New gate `tools/v70/deadcode/deadcode.py` (~10 s). It lists every top-level func/const/signal/var in fps/v66..v70 whose name appears nowhere else in fps, sim, tests, tools, scenes, data or project.godot. Any token counts as a use, quoted strings included, so call()/has_method()/Callable strings are covered.
- Names in KEEP are allowed, each with a written reason.
- Anything else fails the gate.
- Scope: v66-v70 = our own lanes. Files under fps/merge02, weapons and v58-v65 were not touched.

Deleted (18, all "DEAD" in gates/deadcode_red_before_sweep.log; 13 files, -93 lines):
- v70: netcap.trim_dict, veltrace._tick_id
- v69: hexgrid.map_wanted
- v68: mammoth_floor._cok
- v67: basedrop._final_centre, firstshot.ready_all, net/world._jump_latch
- v66: aggro.PLAYER_ID; bfflight/flight 3 unused preloads (HoverWeightV69, DbSlideV68, VtolKeepV66); tacmap3d draws_note, shown_groups, _cov_vehicle; floorwalk._read_fields, _stamp_ok (its doc: "first try, replaced by _hull_ok"); highborn7.source_approved; spawnhitch._made_tick

Kept with a reason (15, in the gate's KEEP table):
- 2 engine virtuals (names_translation)
- 4 PLAY_SAFE gate anchors (ringcover_switch, rockcell_switch, drbc12 aft/turret_switch)
- 3 SafeBuf reader API funcs
- net KIND_VEHICLE protocol constant
- boot.pump_now (documented netstall API)
- The 4 missing hooks below

Dead switch arms: the OFF-arm part of R1 overlaps the OFF backlog burn-down (Costa 14:07Z rule). Only finding 4 was found here; the rest is left to that list.

## Findings: MISSING HOOKS (code exists, its doc names a caller, no caller exists). Not deleted: owner call.
1. **survnet.on_fire** (v68): its doc says "baseguns._fire calls it". No caller exists. survremote notes the SurvBaseGuns node was removed (survnet_noguns_v70), so it is probably dead with the base guns. Confirm, then delete.
2. **e2hold.wreck_from** (v68, ADD1): its doc says "mgr.gd _to_wreck (one marked line)". mgr.gd has no such line, so a wreck does not remember who was aboard.
3. **fortturret.end_line** (v68): its doc says survend.gd adds a per-turret end-screen line. survend calls end_kills but never end_line, so the end screen lacks the "Fortress turrets" line.
4. **aggro.wave_radius + desfront_v66** (data OFF): nothing outside aggro.gd reads front_on()/wave_radius. The switch is inert both ways. OFF backlog row: remove the arm, or re-hook it in desert _waves.

## Checks
- Gate red: on fec5a422 before the sweep, DEADCODE FAIL with 18 unreferenced, rc 1 (gates/deadcode_red_before_sweep.log). After the sweep it passes, rc 0 (gates/deadcode_after_sweep.log).
- Parse: `godot --check-only` on all 13 edited files is OK. Red: a file calling the deleted _final_centre gives "Parse Error: Function not found".
- Golden boot_world: the dump is byte-identical before and after (gates/golden_boot_world_AB.txt, sha256 both).
- Diff scope: `grep '^diff --git'` gives 14 files (13 deletions + tools/v70/deadcode/deadcode.py).

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/R3_1/: DEADCODE_R1_on_fec5a422.diff, gates/, SHA256.txt.

## Ready to fold
Apply the diff. No switch, so no PLAY_SAFE line. Optional: add the gate to the cut gates (python3 tools/v70/deadcode/deadcode.py).

## Questions
1. The 4 missing hooks: re-hook (2, 3) or delete (1, 4)? ★ Delete 1 and 4, re-hook 3 (end screen line, cheap), ask the E2 owner on 2.
