# Grizzly + Elephant merge review (VMERGE2), Claude2, 10 Dec 2026

Each sheet: NOW (R5 as in game) | NEW (merged) | difference x8; same camera, light, pose (rest and each clip's end).
Grizzly 130 -> 54 draws, Elephant 123 -> 24. Triangles, node names, clips identical (probe MERGE). Kept as authored: the Grizzly's tread morph targets, every clip-animated or code-moved node, lamps, screens and the Elephant's see-through glass.
Red seen: the first Elephant build put the glass in the opaque atlas; these stills showed it (front view 0.61% pixels off, glass solid). Fixed: see-through materials keep their own material.

## grizzly

| view_pose | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| grizzly_front_rest | 0.024 | 0.007% |
| grizzly_front_twin_cannon_and__end | 0.024 | 0.005% |
| grizzly_hero_rest | 0.047 | 0.013% |
| grizzly_hero_twin_cannon_and__end | 0.049 | 0.034% |
| grizzly_low_rest | 0.032 | 0.010% |
| grizzly_low_twin_cannon_and__end | 0.033 | 0.023% |
| grizzly_rear_rest | 0.026 | 0.012% |
| grizzly_rear_twin_cannon_and__end | 0.025 | 0.006% |
| grizzly_side_rest | 0.032 | 0.012% |
| grizzly_side_twin_cannon_and__end | 0.032 | 0.010% |
| grizzly_top_rest | 0.054 | 0.016% |
| grizzly_top_twin_cannon_and__end | 0.055 | 0.024% |

## elephant

| view_pose | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| elephant_front_rest | 0.028 | 0.023% |
| elephant_front_scene_end | 0.022 | 0.008% |
| elephant_hero_rest | 0.051 | 0.023% |
| elephant_hero_scene_end | 0.038 | 0.006% |
| elephant_low_rest | 0.044 | 0.020% |
| elephant_low_scene_end | 0.037 | 0.011% |
| elephant_rear_rest | 0.036 | 0.007% |
| elephant_rear_scene_end | 0.040 | 0.014% |
| elephant_side_rest | 0.035 | 0.006% |
| elephant_side_scene_end | 0.038 | 0.010% |
| elephant_top_rest | 0.074 | 0.057% |
| elephant_top_scene_end | 0.069 | 0.053% |

