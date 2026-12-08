# APPLY EDGECAPS_V68 E2: the Trebuchet E2 interior (door open to standing players, no locks at the cockpit stairs and door)

Claude2, 8 Dec 2026. Fiction: a video game. One switch: `edgecaps_v68` (env `REACH_EDGECAPS_V68`), the same switch as #95 and the Anvil. Off = `walk_fix()` returns the craft's walk list unchanged, `walk_caps()` adds nothing, and the E2's walk floor builds exactly as today. A craft with no `<id>_v68.json` is never changed.

## Files (this folder = PC_BATCH_2026-12-08\e2\)
| file | vs ANVIL_c | change |
|---|---|---|
| tree/fps/v68/edgecaps/edgecaps.gd | **REPLACED** (superset) | + `walk_fix(key, col)`, `walk_caps(body, key, col)`, 3 helpers, a `walk_changed` sensor and 10 header lines. Everything ANVIL_c's loader does is unchanged (diff: patches/edgecaps_anvil_c_to_e2.diff, additions only). CRLF. |
| tree/data/v68/edgecaps/vulture_v68.json | NEW | the E2 walk-floor fixes: 2 `walk_replace` entries (the cockpit door's cap plates, 2 pieces each), 1 `walk_add` (the slot fill beside the console), 3 `walk_caps` entries with 9 true cylinders r 0.04 (the stair wedge's top side edges, the console's 2 corners, the door jamb's 4 inner edges). Each entry finds its pieces by box (1 mm) in the real collision file. |
| tree/tools/patch_aboard_edgecaps68.py | NEW | the 2-line hook in fps/v66/craftw1/aboard.gd setup() (diff: patches/aboard_hook_e2.diff) |
| tree/tests/v68/edgecaps/probe_e2_68.gd | NEW | the probe (rows 31-35) |
| tree/tests/v68/edgecaps/e2_bare_game.gd, e2_fakecraft.gd | NEW | the probe's bare mode: a flat ground, a parked Vulture stand-in, a player stand-in |
| tree/tests/v68/edgecaps/ptick.gd, ptbody.gd | NEW in the tree | the player's tick + unstick gauge (the controller's tick; calls the REAL unstick with PT_REAL=1), as in the ANVIL_c cloud tests |

## Fold steps
1. Fold 95d and ANVIL_c first (or with it). The rows set `REACH_UNSTICK_V61=on` and `REACH_UNSTICKDEPTH_V68=on` (95d's unstick.gd).
2. Copy the tree files into the tree. `edgecaps.gd` replaces ANVIL_c's (a superset).
3. `python tools/patch_aboard_edgecaps68.py <tree> --check`, then `--apply`.
   - It adds 2 lines tagged `# EDGECAPS_V68 e2` to fps/v66/craftw1/aboard.gd: `walk_fix` right after `var col: Dictionary = L.collision(id)`, and `walk_caps` right after `c.add_child(walk_body)`.
   - It keeps the file's line endings (CRLF or LF; the laptop's copy came as LF) and writes a `.pre_edgecaps68` backup.
   - `--remove` is byte-exact (tested on LF and CRLF copies). If an anchor is not found exactly once, it changes nothing and exits 2.
4. Check that the tree's `assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json` is sha256 `69eb44ca7e246f99f194bdf5843d9005226f93b33f1f6137ce8d5360be404f40` (the V68 fold copy the laptop sent).
   - If it was rebuilt, the loader refuses the entries whose pieces changed (warning + `refused`), and row 31 FAILs on WALK. Send the new file back for a rebuild of vulture_v68.json (tools/e2_capfile.py in cloud_tests, 1 s).
5. Run rows 31, 32 and 33 (ROWS_E2.md). Rows 34 and 35 are optional (the real desert and the real player; they need the fold's E2 binding switch).
6. When 31 and 33 PASS and 32 FAILs, the switch can go ON: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json. It turns on the #95, Anvil and E2 fixes together.

FOLD_LOG line (suggested): `edgecaps_v68 E2 (EDGECAPS_V68): Trebuchet E2 walk floor via 2 aboard.gd hook lines + edgecaps.gd walk_fix/walk_caps: cockpit door cap plates split (standing players get through the door: routes 20 -> 23 of 23), slot fill beside the +x console, true cylinders r 0.04 on the stair wedge's side edges, the console corners and the door jambs (locks at the cockpit stairs 0 of 30 walks at 24 headings, was 3-9 of 29 at every heading); 71 -> 83 walk shapes, walk-only; box-matched, refused if the collision file changes; red REACH_EDGECAPS_V68=off; rows 31-33 (34-35 optional desert).`

## Nothing else changes
- No .glb, no collision json, no model file is touched (the collision json is only read, and its sha is noted in vulture_v68.json `source`).
- Shots: every added piece is on the walk-only layer 512, as the walk floor itself.
- Other walk-in craft: no `<id>_v68.json` file, so `walk_fix` returns their walk list unchanged.
