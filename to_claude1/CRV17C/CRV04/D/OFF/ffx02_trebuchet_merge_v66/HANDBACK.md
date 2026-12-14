# ffx02_trebuchet_merge_v66: removal candidate, dead since Trebuchet E2 (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- It is the merge_flag of the Trebuchet T1 model row (models/vulture). loader.model('vulture') picks the vulture_e2 row whenever e2() is on (fps/v66/ffx02/loader.gd:68), and ffx02_trebuchet_e2_v66 is ON in data (E2 approved by Costa 7 Dec). So the T1 row and this flag are never read.
- Proposal after Costa's OK: remove models/vulture (T1) + this flag. ffx02_trebuchet_t1_v66 (row 57) goes in the same removal, except its 'needs' use in craft('vulture'), which e2() already bypasses. Nothing deleted now.

## REMOVED-arm diff built (14:25Z 14 Dec, date -u; coordinator 14:20Z). Ship as a diff; Claude1 decides whether to land it
- Diff: REMOVE_ffx02_trebuchet_merge_v66_on_main_fec5a422.diff (sha256 dc6bd071), files: data/v66/ffx02/ffx02.json data/v70/swreg.json tests/operational/test_old_model.gd 
- Golden before/after: the three removals applied together on main fec5a422 + J-42.
  - boot_world: byte-identical to the base dump (cmp).
  - wave_schedule: byte-identical (cmp).
  - Both run in the cloud. The PC-only goldens (hit/damage, soldier_trace, flight_tape) don't read these flags.
- Touched tests: tests/operational/test_old_model.gd (key dropped from the FFX02 put-back row).
- Harmless leftovers that name the flag in fixture dicts (no effect once it's gone): tests/v66ffx02/probe_ffx02_draws.gd:122, unit_ffx02_hull.gd:95, probe_ffx02_unit.gd:48 (its nomerge arm no longer un-merges T1), tests/trbe2_smoke/smoke.gd:125, tests/v68/r4bcheck/probe_r4b_gaps.gd:30, tools/fold_ffx02_*.py (history).
- Behaviour note: if T1 is ever switched on again it uses the merged model (merge_flag gone). T1 is retired by E2 (Costa 7 Dec).

## Missing-flag check (15:07Z 14 Dec, date -u)
- Safe. fps/v66/ffx02/loader.gd flag() reads a missing flag as FALSE (flags.get(name, false), line 30), not the V58 missing = ON rule. No v58 loader reads ffx02 flags.
