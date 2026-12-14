# Dead-flag sweep: 6 ON flags with no game reader REMOVED (2026-12-14T15:35:23Z, cloud, base PC main fec5a422)
Coordinator 15:10Z: "Same treatment for any other ON flag you find with no reader." Reason for each: the flag is true in data, but no game code reads it, so it switches nothing. A reviewer sees it as dead.

## How they were found (scan of all 910 true flags on fec5a422)
- The name never appears in any .gd/.py/.gdshader outside tests/ and tools/, and REACH_<NAME> never appears either.
- It is never a value in any data row ("flag", "merge_flag", "needs" or any other field). Checked per the coordinator's 15:22Z FF2 note: a grep over data/**/*.json for the quoted name, excluding the defining line, returns 0 for all six.
- No composed names. The only composed flag reads are factory_v58 id+"_v58" (vehicle ids) and vehu variant_id+"_v58". None of the six is a vehicle id.
- Runtime proof for one: tests/v58/test_night2_econ.gd --control=noslot (env REACH_ECON_SLOT_V58=off) prints "ECONSLOT CONTROL noslot: GREEN (BLIND)" on fec5a422 (econslot_red_blind_on_base.log).
- Kept, because they ARE read: crv16_desertroute and texcap_v58 (tools), coyoteboard_v70 (test harness), site_yards and ffx02_trebuchet_e2_merge_v66 (data rows), and the archer tunables preview flags (sealed lab file, EXEMPT on purpose).

## Removed (diff deadflags6_REMOVE_on_fec5a422.diff, sha d039d56e..., 8 files, git apply --check clean)
| flag | file | was meant to |
|---|---|---|
| econ_slot_v58 | data/v58/night2.json | a destroyed turret frees its slot (now always) |
| encounters_v58 | data/v58/encounters.json | encounter-plan checker switch (the plan.gd checker reads values only) |
| motion_cache_v572 | data/v572/hangar.json | hangar motion cache |
| sins_picks_v58 | data/v58/world.json | Sins model picks |
| upright_exit_v58 | data/v58/bodyfix.json | upright body on leaving a craft |
| wave_depart_v58 | data/v58/waves.json | director sends the Spirit leave order (director.gd now always retires after depart_after_s) |
- data/v70/swreg.json: the 6 entries removed.
- tests/operational/test_old_model.gd: the 6 keys removed from their EXEMPT lists (the encounters_v58-only entry removed).

## Checks
- test_old_model.gd after: OUTSIDE is red already on fec5a422 (hundreds of v68-v70 flags with no put-back, not mine). None of the six appear in its list.
- V58 loaders read a missing flag as ON (fps/v58/loader.gd flag(): default true; hangar_v572.on(): default true). So any stale caller would still get true, the value it had.
- test_sw2d_fold.gd's motion_cache_v572 row reads hangar_v572.on() and still gets true by default: unchanged.

## Stale test arms (left as they were; they set env for flags nothing reads)
- ci/verify.sh "ECONSLOT-OFF" (test_night2_econ --control=noslot): already BLIND on fec5a422.
- ci/verify.sh "BODYFIX-UPRIGHT-OFF" (test_bodyfix uprightoff) and "SMLEAVE" / LEAVE-WAITS (test_sm_transport, depart off): their control has no reader. Expect blind or failing. Not run here (they need the merge02 board scenario). CI owner: drop these arms or point them at the real code path.
- PLAY_SAFE: none.

## Follow-up (2026-12-14T15:41:14Z): the 3 blind CI arms (diff blindarms3_after_deadflags6.diff, sha e283e003..., 5 files; apply AFTER deadflags6; stacked apply checked clean on fec5a422)
- ci/verify.sh ECONSLOT-OFF: removed (its lever econ_slot_v58 had no reader; GREEN (BLIND) on fec5a422). tests/v58/test_night2_econ.gd: control noslot removed; ECONSLOT / ECONSAVE rows and control nosave unchanged.
- ci/verify.sh BODYFIX-UPRIGHT-OFF: removed (upright_exit_v58 had no reader). tests/v58/test_bodyfix.gd: control uprightoff removed; HIT/UPRIGHT/F8 rows and their other controls unchanged.
- SMLEAVE: kept and REPOINTED at a real lever. tests/v58/test_sm_transport.gd _build(depart=false) now sets the director's own depart_after_s to 1e9 (Dir.adjust, the same call the board already used for 6 s) instead of the dead env. LEAVE-WAITS now really tests "the Spirit waits until ordered". Its controls noorder/deadok were already real (smp1). tests/v58/smp1_base_save.gd: dead env line commented out.
- Checks: all 4 scripts parse; bash -n ci/verify.sh OK. test_sm_transport --arm=leave stops at LEAVE-ARRIVE in the cloud both before and after (no Spirit lands on the cloud board), so the LEAVE rows are a PC/CI row (smleave_cloud_*.log).
