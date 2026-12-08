# ROWS: TRBE2 PIT v2

Row 05 (05_e2_screens_look), bat unchanged. New lines in the log, in this order (cloud run, approved camera point):

```
TRBE2 pit camera: @Camera3D@6 fov 85.0 near 0.10, point in the model's frame (+Z nose) (-0.00, 6.35, 14.30), the game's view looks 0.0 deg off the nose line, model origin in the craft (0.00, 0.00, 0.00)
TRBE2 mask |...|            (18 lines, the sampled mask)
TRBE2 pit regions, open % of each ninth of the frame: top left 100, top centre 100, top right 100, middle left 61, middle centre 72, middle right 61, bottom left 0, bottom centre 0, bottom right 0
TRBE2 pit view v2: frame 1280 x 720, 57600 px sampled, measure camera down the nose, 4 glass panes found, open 54.9 % (glass made clear), as drawn 24.0 % (the 7 Dec rule), glass lets 0.96 of the light through, 56.3 % of the open pixels change more than 0.06 through the glass as drawn, noise 0.0 %, cockpit on 45.1 % of the still pixels
TRBE2 pit control craft hidden: fails as it should (open 100.0 %, cockpit on 0.0 % of the still pixels, glass light 1.00, camera height 6.35 m)
TRBE2 pit control dark glass: fails as it should (open 55.2 %, cockpit on 44.8 % of the still pixels, glass light 0.48, camera height 6.35 m)
TRBE2 pit control camera 0.45 m low: fails as it should (open 34.3 %, cockpit on 65.7 % of the still pixels, glass light 0.97, camera height 5.90 m)
TRBE2 pit took N ms with its controls
TRBE2 PITREDS PASS 3 of 3 controls fail as they should (craft hidden fails, dark glass fails, camera 0.45 m low fails); need 2 or more run, all failing
TRBE2 PIT PASS cockpit view on, 54.9 % of the frame open through the glass (gate 50..99 %), glass lets 0.96 of the light through (gate 0.75 or more), noise 0.0 %
TRBE2 PITEYE PASS camera height 6.35 m, approved camera point 6.35 m (+0.00 m; gate within 0.05). Along the nose 14.30 m (approved 14.30), sideways -0.00 m: information
```

| row | env added to row 05 | expect | exit |
|---|---|---|---|
| 05 green, after the data row (offset y 0.90) | none | PITREDS PASS, PIT PASS (open 53 to 57%), PITEYE PASS (6.35 m), VERDICT PASS | 0 |
| 05 before the data row (the fold today) | none | PITEYE FAIL (6.20 m, -0.15), PIT FAIL (about 49%, open under 50%) | 1 |
| 05p whole-row red, optional | TRBE2_PITRED=eye | PIT FAIL (about 34%), PITEYE FAIL (5.90 m) | 1 |
| other whole-row reds, optional | TRBE2_PITRED=1 or darkglass | PIT FAIL (craft not drawn; glass light about 0.48) | 1 |

The row summary takes the last three matching lines: PIT, PITEYE and VERDICT. The VERDICT json carries pit_open_pct, pit_as_drawn_pct, pit_glass_light, pit_noise_pct and pit_eye_y. With TRBE2_SHOTS set, v2 makes the folder and saves pit_game_view.png, pit_drawn.png, pit_clear_glass.png and pit_hidden.png.

The PIT step now sits at the parked start (after the draws step), so the flight, missile, glow and landing steps run as before, a few seconds later.
