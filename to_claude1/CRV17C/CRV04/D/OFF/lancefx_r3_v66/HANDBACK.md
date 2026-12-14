# OFF row lancefx_r3_v66 (Lance Round 3 engine study): arm REMOVED (2026-12-14T15:10:04Z, cloud, base PC main fec5a422)
Reason: Costa 1 Dec 2026 (Lance job, approving Round 3 visuals 01:50Z): he likes the Lance's speed and thrusters, "don't change". This arm only ever replaced those thrusters (+46 draws a craft). Decided by Costa; no clip, no tap needed (coordinator 15:07Z).

## Diff lancefx_r3_v66_REMOVE_on_fec5a422.diff (sha 4a4028a5..., 8 files, git apply --check clean on fec5a422)
- fps/v66/lance/bind.gd: the LanceEnginesV66 attach block removed; sockets() always returns the 4 FX_THRUST sockets for the Round 3 Lance (game plumes).
- fps/v66/lance/engines.gd (+ .uid) deleted.
- data/v66/lance.json: flag + doc removed, engines._doc notes the removal.
- data/v70/swreg.json: lancefx_r3_v66 entry removed.
- tests: probe_lance.gd / probe_lance_game.gd stop printing the flag; G-BOUND needs 4 sockets always; clip_lance.gd labels say "game plumes".
- Left on purpose: assets/v66/lance/fx/ study files (sealed Round 3 art + PROVENANCE; reference.gd now unreferenced; Lance_palette.gd is still used by model.gd). tests/operational/outside_frozen_2026-12-02.json keeps its dated entry (a coverage list; a stale key is harmless).

## Checks (cloud; AIR-01 glbs from C2_AIR01_Lance_pkg1 copied into the scratch tree)
- Gauge identical: probe_lance.gd before (fec5a422) vs after: same 23 row verdicts (md5 of NAME: verdict list 565b7b15 both). The 3 FAILs are the same in both (SHIP-INERT old all-flags-off row; CLIP-GEAR/CLIP-CANOPY cloud clip timing). probe_lance_before.log / _after.log
- Can't flip ON: loader.flag() default for a missing key is false (fps/v66/lance/loader.gd:28), and nothing reads the name any more: with REACH_LANCEFX_R3_V66=on after removal the verdicts are the same 23 (before removal env on added ROW-ATTACH FAIL, 0 sockets). probe_lance_after_envon.log
- boot_world (tests/golden/g_boot_world.gd, REACH_DESERTGAME_V66=on, same machine): before vs after dumps byte-identical (5375 B, 14 keys, 0 diffs). boot_world_before.json / _after.json
- PLAY_SAFE: nothing to add (no switch left). The bat must not carry REACH_LANCEFX_R3_V66 (harmless if it does).
