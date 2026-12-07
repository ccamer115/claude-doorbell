# Trebuchet E2 game-ready: revision 2, the binding update (DELTA 1)

Written 2026-12-07T01:44Z by Claude 2. The first delivery was 7 Dec 01:20Z. Claude1 ruled on its three open points at 01:26Z. This revision puts those rulings into the files. Nothing you can see changed: no triangle, no texture, no clip. Nothing here has run in the real game.

## What was ruled, and what changed

1. **Missile launchers on the six bay muzzles; the old drum names only as aliases at the bay centres.** The sockets file has a new `weapons` block that lists MUZZLE_BAY_L1..3 and R1..3 as the launchers. In the four model files the nodes DRUM_L, DRUM_R, MUZZLE_DRUM_L and MUZZLE_DRUM_R moved from T1's place (6.6 m above E2's deck) to the centre of their side's three bay muzzles.
2. **FX_THRUST_MAIN_L and R are aliases of FX_THRUST_L and R; a missing socket must fail the check.** The sockets file has a new `aliases` block. The engine check has a binding section and exits with code 1 when a name does not resolve.
3. **Damage rows renamed from DRUM_L and R to ENGINE_L and R, old names as aliases for one version.** The sockets file has a new `damage` block, and the proposed table row names both.
4. **Guesses accepted as defaults** (detail levels from 60 m and 200 m, lift anchor face 4.4 m) are written down as defaults in APPLY.md section 3 and in the proposed rows.

The switch stays OFF. APPLY.md section 4 says what the reading code has to do; that code is not in the cloud, so it was not changed or run.

## Files (sha256, first 16 characters)

| file inside TRB_E2_GR_game.zip | 01:20Z | now | |
|---|---|---|---|
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2.glb` | 156bc43c7703ddbf | be3ca722973f9318 | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_lod1.glb` | 9a82385d66eea6a7 | 41f0bb0908921d2d | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_lod2.glb` | 5257f87834e592de | 127dd945ab956a72 | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_COLLISION.glb` | 8ba48ee337ad12c3 | 4282d731f2dbd48a | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_MODES.json` | ce5ba7c860416bde | 27aeb4ff162a79e2 | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json` | 10f39b815159d641 | a8b3b8f09d17e8ac | changed |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_albedo.png` | bad7af75be37a5fd | bad7af75be37a5fd | same |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_orm.png` | 03814fa941e9ff2c | 03814fa941e9ff2c | same |
| `game/assets/v66/ffx02/trebuchet_e2/trebuchet_e2_emission.png` | 688d8148fcd6a0b4 | 688d8148fcd6a0b4 | same |
| `game/assets/v66/ffx02/sockets/trebuchet_e2.json` | 8ff74a2d2218c7ee | c055d06c687b6ece | changed |
| `game/tests/trebuchet_e2/check_e2.gd` | 2698476d38535914 | 8db0b2f026cea70f | changed |
| `proposed/ffx02_trebuchet_e2_rows.json` | (new file) | e62d6395fe231e87 | new |

Also new or rebuilt in the folder: TRB_E2_GR_delta1_binding.zip (only the changed game files, this note, APPLY.md and CHECKS.txt), TRB_E2_GR_master.zip (the four marker nodes moved in the Blender master), TRB_E2_GR_src.zip (scripts), NOTES_E2_GR.md, APPLY.md, CHECKS.txt, the handback, phone sheet 4 (one more check line), MANIFEST.json, SHA256.txt, READY.txt.

Not touched, same bytes as at 01:20Z: TRB_E2_GR_review_720p.mp4, phone sheets 1 to 3, TRB_E2_GR_stills.zip, PROVENANCE.md, and the three textures inside the game zip.

## If the 01:20Z files are already in a tree

1. Unzip TRB_E2_GR_delta1_binding.zip over it. The paths are the same as in the game zip.
2. Let Godot import the four GLBs again.
3. If the two game scenes or the collision file were already made from the 01:20Z GLBs, make them again: the four marker nodes sit inside them.
4. Run tests/trebuchet_e2/check_e2.gd. The last line should read `GD RESULT binding PASS`.

## Proof that nothing else changed

Each model file against the same file as delivered at 01:20Z:
  trebuchet_e2.glb            baseline is the delivered file: yes; binary part (meshes, texture coordinates, clip keys; 1596856 bytes): identical; materials, meshes, clips and all other nodes: identical; nodes that differ: DRUM_L, DRUM_R, MUZZLE_DRUM_L, MUZZLE_DRUM_R
  trebuchet_e2_lod1.glb       baseline is the delivered file: yes; binary part (meshes, texture coordinates, clip keys; 837828 bytes): identical; materials, meshes, clips and all other nodes: identical; nodes that differ: DRUM_L, DRUM_R, MUZZLE_DRUM_L, MUZZLE_DRUM_R
  trebuchet_e2_lod2.glb       baseline is the delivered file: yes; binary part (meshes, texture coordinates, clip keys; 386832 bytes): identical; materials, meshes, clips and all other nodes: identical; nodes that differ: DRUM_L, DRUM_R, MUZZLE_DRUM_L, MUZZLE_DRUM_R
  trebuchet_e2_COLLISION.glb  baseline is the delivered file: yes; binary part (meshes, texture coordinates, clip keys; 235296 bytes): identical; materials, meshes, clips and all other nodes: identical; nodes that differ: DRUM_L, DRUM_R, MUZZLE_DRUM_L, MUZZLE_DRUM_R
  trebuchet_e2_albedo.png     identical to the delivered file
  trebuchet_e2_orm.png        identical to the delivered file
  trebuchet_e2_emission.png   identical to the delivered file
  DRUM_L         from (-4.6000, 11.8850, -5.2000) to (-4.6069, 5.8968, 6.8500)
  DRUM_R         from (4.6000, 11.8850, -5.2000) to (4.6069, 5.8968, 6.8500)
  MUZZLE_DRUM_L  from (-4.6000, 14.4018, -3.4238) to (-4.6069, 5.8968, 6.8500), now turned to the bays' launch axis
  MUZZLE_DRUM_R  from (4.6000, 14.4018, -3.4238) to (4.6069, 5.8968, 6.8500), now turned to the bays' launch axis
BINDING DELTA PASS: no triangle, texture or clip changed; four marker nodes moved
BINDING DELTA RED (one more node moved 50 mm): fails as it should

## Checks on this revision

- Engine check, binding section: binding PASS.
  - bind sockets 8 anchor names (T1's sockets file) and 26 node names; unresolved []  PASS
  - bind launchers muzzles a side [3, 3], old drum names worst 0.0000 mm from the centre of their side's muzzles, launch axis 0.0000 deg off  PASS
  - bind damage parts, meshes matched by hulldmg's name rule (old names through damage.aliases) ["ENGINE_L:1", "ENGINE_R:1", "DRUM_L:1", "DRUM_R:1"]  PASS
- The same script on the 01:20Z sockets file ends FAIL with exit code 1 (CHECKS.txt, section 3).
- RESULT 9 of 9 checks pass with their controls failing. The new one is J:
  - J binding data         PASS   20 names from the sockets file are nodes in all four model files, the two old thrust names and the two old damage names resolve, old drum nodes 0.0000 mm from the centre of their side's three muzzles
- The sweep and the collision check work on the builder's geometry, which did not change. Their 01:20Z results stand and were not run again.
