# Badger merge review (SP42 Badger R10), Claude2, 10 Dec 2026

Each merge sheet: NOW (R10 as folded, 285 draws) | NEW (merged, 72 draws) | difference x8. Same camera, light and pose; drive pose (0 s) and locked pose (3.30 s).
Triangles, node names and the clip are identical (probe MERGE check).

| view | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| merge_front_drive | 0.042 | 0.004% |
| merge_front_locked | 0.054 | 0.006% |
| merge_hero_drive | 0.060 | 0.012% |
| merge_hero_locked | 0.070 | 0.014% |
| merge_rear_drive | 0.035 | 0.011% |
| merge_rear_locked | 0.040 | 0.006% |
| merge_side_drive | 0.073 | 0.044% |
| merge_side_locked | 0.083 | 0.036% |
| merge_top_drive | 0.052 | 0.016% |
| merge_top_locked | 0.056 | 0.014% |
| merge_wheel_drive | 0.188 | 0.030% |
| merge_wheel_locked | 0.175 | 0.023% |

LOD pop check (lod_*): the two meshes either side of each switch distance, through the 12 deg turret zoom (worst case) and the 75 deg normal view. LOD1 from 159 m, LOD2 from 531 m. The _crop sheets are the 12 deg view enlarged. At these distances shadows are past the shadow range, so the vehicle reads flat-lit in both halves.

| switch | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| lod_lod1_fov12 | 0.134 | 0.367% |
| lod_lod1_fov75 | 0.003 | 0.008% |
| lod_lod2_fov12 | 0.029 | 0.061% |
| lod_lod2_fov75 | 0.001 | 0.002% |
