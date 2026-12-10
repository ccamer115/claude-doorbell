# VMERGE3 PC package: Titan Beetle (scarab) merged per mesh node (Claude2, 10 Dec 2026)

Claude1 01:55Z / 02:03Z. Switch scarab_merge_v68, OFF.
Apply order: VMERGE_PC, then VMERGE2_PC, then VMERGE_TREADROLL_ADD, then this. The tool checks the earlier versions by sha (stage2/ and stage/ hold them).

## What it does
- The Titan Beetle goes from 91 to 33 draws.
- 10 Beetles built the way the survival heavy wave builds them (vehicle_v58 row 'scarab', headless, laptop master): 910 draws OFF, 330 ON.
- Merged PER MESH NODE (merge_glb.py --pernode). Each of the 22 mesh nodes keeps exactly its own triangles, so the following see the same parts:
  - the collider boxes (19, one per part, the FOOT boxes included)
  - the walker legs and the DOWNED clip
  - the beetleguns nodes
- Each node gets one flat atlas surface; glowing materials are kept.
- Based on beetleslow_v68 (beetleguns.gd aba9eaf9). This package ships NO beetleguns.gd and no other game code. It only adds a model file, replaces the data and probe files, and adds one OLDMODEL key.

## Steps
1. Dry run: `python -I apply_vmerge3.py <tree> x` -> CHECK OK.
2. Apply: `python -I apply_vmerge3.py <tree> <new backup dir> --apply`. Then run `godot --headless --path <tree> --import`.
3. Gate: `godot --headless --path <tree> --script res://tests/v68/vmerge/probe_vmerge.gd` -> `VMERGE: PASS (34/34)`.
   - New rows: PARTBOX_scarab (22 nodes, same triangles and box), BUILT_scarab (the vehicle_v58 build draws 33 with the merge ON) and GUNNODES_scarab.
   - GUNNODES_scarab: MUZZLE_AA, MUZZLE_AA_2, BARREL_FOCUS, MUZZLE_FOCUS, TURRET_AA and BARREL_AA resolve on the build with the merge ON, with the source transform. The beetleguns names are read from data/v67/beetleguns.json at gate time.
4. Reds:
   - `-- --red=off`: 6 FAIL.
   - `-- --red=unmerged`: 5 DRAWS FAIL.
   - `-- "--red=swap=scarab=<abs>/tools/red_nogroup_scarab.glb"`: FAIL MOVERS and PARTBOX.
   - `-- "--red=swap=scarab=<abs>/tools/red_muzzle_moved_scarab.glb"` (MUZZLE_FOCUS moved 5 cm): FAIL GUNNODES.
5. Put back: `python -I apply_vmerge3.py <tree> <backup dir> --putback`. On the laptop, put-back then re-apply was tested.

## Stills
The VMERGE3_beetle_*.jpg sheets show NOW | NEW | diff x8.
- Mean difference is 0.07-0.24/255; at most 0.5% of pixels are off by more than 8/255.
- The remaining difference is the specular highlight on the shell (8-bit roughness/metal in the atlas).

Laptop master gates: VMERGE 34/34, Badger 11/11, OLDMODEL1209, floor 10/10.
