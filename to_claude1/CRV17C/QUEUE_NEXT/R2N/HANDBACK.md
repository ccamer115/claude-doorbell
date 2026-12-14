# R2N Spirit-of-Fire leftovers: post-demo fold diff PREPARED, NOT APPLIED (cloud, main fec5a422)
finished_utc: 14:08Z 14 Dec (date -u), machine: cloud. Fiction: a video game. Nothing removed; Costa's OK needed before this goes in.

## Finding that corrects Q22 (read from the code)
Q22 listed 6 stale OFF arms. On main only 3 are real switches with a live reader:
- sof_r7_v61 (fps/v61/r7/loader.gd on(), data ON): real.
- sof_canon_m02 (sim/merge02/sof_canon.gd, data ON): real.
- mapspirit_v59 (fps/v59/mapa/loader.gd raw_on(), data ON, env REACH_MAPSPIRIT_V59 still flips it): real.
- mapspirit_sym_v58: ALREADY folded. sym_on() returns true unless a test override is set; the data flag/env is not read (the header comment in mapspirit_v58.gd line 2 is stale).
- mapspirit_twins_v58: no reader. It is only a constant true in hangar_v572.gd's "have" table. Nothing to fold.
- mapspirit_layout_v58: its ON arm is the dead one, not the OFF arm. objective_v58.layout_on() returns false whenever r7 is on (live since V61). Folding means removing option C's layout code (trench, overlay_parking, cover_list) once r7 is folded. Listed in tier 2, not touched.
The hangar is not on the demo path (desert_nospirit_v70 ON), so none of this touches the demo.

## Tier 1 diff (prepared): r2n_spirit_fold_on_main_fec5a422.diff (sha256 0a494fbe, 5 files)
- r7 on() -> true; sof_canon _on -> true; mapa raw_on() -> true (env no longer flips it); the REACH_MAPSPIRIT_TWINS_ONLY debug arm is removed (3 lines).
- Default path unchanged by construction: all 3 flags are ON in data, so readers returned true before too.
- Gauge tests/v70r2n/fold_probe.gd, run with REACH_MAPSPIRIT_V59=off: folded PASS (all true). Red on the unfolded tree FAILS (mapa=false).
- Parse check: --check-only clean on the 4 files.

## Tier 2 (after the OK): TIER2_CALLSITES_AND_TESTS.txt
- The game call sites whose OFF branch becomes dead (r7_on / mapa_on / raw_on / R7Ext / SofCanon factor).
- 43 test/tool scripts that set these envs off. Each one gets retired or re-aimed with the fold. Their reds stop working once tier 1 lands, so land tier 1 and tier 2 together.

## Interior rounds tidy list (13 folders, 4 tracked files each: piece.json + 3 .import)
- R1-R3, R5-R12, BRIDGE: not read by the game. They are referenced by data/board/recipes.json + pair_cache.json, which only tools/board/assemble_drafts.gd reads. Deleting them breaks that tool's recipes.
- R4: referenced only by assets/interior_library/MANIFEST.json. This is the one safe tidy.
- Proposal: tidy R4 only. Keep the rest while the board draft tool is in use. No size win in git (tiny json/import files). Nothing deleted.

## PC owed
Hangar gauges (tests/v61/r7/*, tests/v59/mapa/test_mapsolid) after tier 1+2. The space hangar can't run in the cloud (no ship art).
