---
id: OFF backlog row 34 desfront_v66 (CRV04 D burn-down, Costa 14:07Z no-OFF rule)
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: DONE (REMOVED, dead arm)
finished_utc: 2026-12-14T14:20Z
machine: cloud
base: PC main fec5a422; diff applies AFTER CRV17C/QUEUE_NEXT/R3_1/DEADCODE_R1_on_fec5a422.diff
---
# desfront_v66 removed: it was inert both ways (its desert hooks were never folded)

## Reason (written, per the rule)
desfront_v66 (J-96, 28 Nov) was meant to make the desert host's 45 s Amalgam waves spawn 250-400 m out and walk to the nearest living UNSC soldier. Its code lives in fps/v66/aggro/aggro.gd (wave_radius, front_goal, tick, _tick_squads), but nothing calls it.
- The J-96 fold hooked brain.gd and director.gd only ("8 of 8 hook lines": brain 5, director 3).
- desert_game_node._waves still hard-codes `900.0 + float(waves % 4) * 200.0` and `goal = Vector3(0, 0, 0)` (gates/inert_proof_fec5a422.txt).
- So ON and OFF gave the same game. That desert wave path also only runs outside survival: surv.on() returns early.
Turning it ON would mean writing and tuning new hooks in a mode the demo doesn't use. Removing the dead arm is the honest call. If Costa wants the front behaviour back, it should be a new switch with real hooks.

## What the diff does (5 files)
- fps/v66/aggro/aggro.gd: removes front_on, wave_radius, front_goal, _reaim_t, tick and _tick_squads, plus their stats keys; the header line now says REMOVED.
- data/v66/aggro.json: removes the desfront_v66 flag, its 5 values (wave_r_min_m, wave_r_step_m, front_reaim_s, front_reaim_min_m, front_commit_s) and its _comment sentence, which now says REMOVED with the reason.
- tests/v66aggro/fold_gate_j96.gd: drops desfront from its flag list and print.
- data/v70/swreg.json: drops the desfront_v66 entry.
- tools/v70/deadcode/deadcode.py: drops the wave_radius KEEP row (no longer needed).

## Checks
- deadcode gate: before = wave_radius listed as a MISSING HOOK; after = PASS, 0 unreferenced, 14 kept (gates/).
- grep: no reader of desfront_v66, front_on, wave_radius, front_goal or front_reaim left in fps/sim/tests/tools/data (only the frozen 2 Dec snapshot tests/operational/outside_frozen_2026-12-02.json still names it, as history).
- Parse: `godot --check-only` on aggro.gd is OK.
- Golden boot_world: byte-identical (gates/golden_boot_world_AB.txt).
- fold_gate_j96: FOLD-HOOKS and FOLD-LOAD PASS. FOLD-STAMP and FOLD-OFF already FAIL on fec5a422 (aggro_v66/squad/rays have been ON since the fold); this change does not alter that.
- swreg check: already RED on fec5a422 for 24 unregistered newer switches (not this row); after the change there is no desfront row in data or registry.

## PLAY_SAFE
None: nothing is left to switch. A REACH_DESFRONT_V66 line in a bat (there is none on fec5a422) would now do nothing, exactly as before.
