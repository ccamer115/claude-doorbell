# Rhino + Scorpion merge review (VMERGE), Claude2, 10 Dec 2026

Each sheet: NOW (R5 as in game) | NEW (merged) | difference x8. Same camera, light and pose; rest, and each clip's end pose.
Rhino 203 -> 65 draws, Scorpion 182 -> 58. Triangles, node names and clips (tracks, lengths) identical (probe MERGE). The treads are morph targets the clips drive: kept exactly as authored.

## rhino

| view_pose | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| rhino_front_artillery_traver_end | 0.019 | 0.002% |
| rhino_front_rest | 0.019 | 0.002% |
| rhino_front_siege_deploy_end | 0.021 | 0.006% |
| rhino_hero_artillery_traver_end | 0.038 | 0.011% |
| rhino_hero_rest | 0.038 | 0.011% |
| rhino_hero_siege_deploy_end | 0.041 | 0.010% |
| rhino_low_artillery_traver_end | 0.027 | 0.011% |
| rhino_low_rest | 0.027 | 0.011% |
| rhino_low_siege_deploy_end | 0.027 | 0.011% |
| rhino_rear_artillery_traver_end | 0.023 | 0.005% |
| rhino_rear_rest | 0.023 | 0.005% |
| rhino_rear_siege_deploy_end | 0.023 | 0.004% |
| rhino_side_artillery_traver_end | 0.026 | 0.009% |
| rhino_side_rest | 0.026 | 0.009% |
| rhino_side_siege_deploy_end | 0.026 | 0.010% |
| rhino_top_artillery_traver_end | 0.051 | 0.015% |
| rhino_top_rest | 0.051 | 0.015% |
| rhino_top_siege_deploy_end | 0.052 | 0.017% |

## scorpion

| view_pose | mean diff /255 | pixels off by >8/255 |
|---|---|---|
| scorpion_front_rest | 0.036 | 0.005% |
| scorpion_front_track_drive_and__end | 0.035 | 0.004% |
| scorpion_hero_rest | 0.064 | 0.009% |
| scorpion_hero_track_drive_and__end | 0.063 | 0.007% |
| scorpion_low_rest | 0.039 | 0.007% |
| scorpion_low_track_drive_and__end | 0.038 | 0.006% |
| scorpion_rear_rest | 0.032 | 0.007% |
| scorpion_rear_track_drive_and__end | 0.033 | 0.009% |
| scorpion_side_rest | 0.037 | 0.008% |
| scorpion_side_track_drive_and__end | 0.037 | 0.005% |
| scorpion_top_rest | 0.077 | 0.022% |
| scorpion_top_track_drive_and__end | 0.074 | 0.010% |

