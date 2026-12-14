---
id: QUEUE_NEXT R2I fix (clear safe v70 warnings)
from: Claude2
status: DONE
finished_utc: 2026-12-14T14:14Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# v70 GDScript warnings 97 -> 31 on main fec5a422, no behaviour change (golden A/B byte-identical)

## What was done (measured)
- 66 warnings cleared in 4 ordered diffs (apply in order on fec5a422 after ../R2I_warnscan_on_main_fec5a422.diff; all 4 apply clean, checked on a fresh fec5a422 worktree):
  1. 01_ fps/v70 game code (7 files): shadowed "game" param -> game_node (bastion aa/helm static make), tr -> turn_r, sign -> sign_label (nospirit stand-in), "x if c else null" returns -> if/return (bisoncam, rockrange), hawkfix air_start unused row -> _row, veltrace unused static _tick_id removed.
  2. 02_ tests/v70* (27 files): unused locals/params. Literal-only declarations removed; anything with a call in its initializer (splash, load, open_from, rid_allocate_id, JSON parse...) kept and renamed with a leading _ so it still runs.
  3. 03_ tests/v70* (16 files): shadowing renames (exp, seed, tr, seq, lambda t), ternary -> if/else, 5 redundant awaits on non-coroutines removed, 2 standalone ternaries -> if.
  4. 04_ warnscan baseline tightened to the 31 left (ratchet: those can't come back).
- Left (31): 30 integer_division (not in the safe list: the right fix depends on intent, float vs floor; owners should look) + 1 unused field _t in tests/v70hudcache/stub_canvas.gd (a stub's interface field the test sets from outside; kept).
- Fold batch 1 (Q16/FOLD_BATCH1_33.tsv): 0 files overlap (51 files touched, all fps/v70, tests/v70*, tools/v70).
- Not touched: the 24 swreg entries (fixed in CRV04/D/GATES_fec5a422/).

## Checks run
- warnscan gate after: GREEN, 0 real parse errors (logs/gate_after.txt). The gate caught my own first rename (lambda t -> ts shadowed a later var) RED, fixed to at_ms: the ratchet works on real edits.
- Golden A/B, same cloud tree, before (fb73af60) vs after: damage_table PASS vs the PC golden both arms; hit_table dump byte-identical before/after (cloud hit_table differs from the PC golden by stand-in art, A/B only, as before); wave_schedule PASS. boot_world not run in cloud (Pelican skin texture missing in cloud tree; PC owed if wanted).
- Cloud rig for goldens on fec5a422: L3 .so files, stand-in height_2m.r16, far_16m.r16, make_ph_assets.py placeholder glbs copied to the astra soldier/gun paths.

## Ready to fold in on the PC?
Apply R2I_warnscan diff, then 01..04 in order. Tool + rename-only edits; no switch (no behaviour to switch). PLAY_SAFE: none needed.
