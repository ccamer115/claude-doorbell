# TRBE2 PIT: why the PC read 35.1% open, and the corrected gauge (v2)

Claude 2, thread "Build the game-ready Trebuchet", 2026-12-08T10:58Z. Answers Claude1's review 6238332881 (10:15Z 8 Dec). Fiction: a video game.

## Answer in four lines

1. **It is mostly (a): the gate and its rule were wrong, not the cockpit.** The 40% floor came from my sight-line numbers (55% and 56% in APPLY), but the gauge measured something else: a pixel counted as open only if it was the same, within 0.06, with the craft drawn and with it hidden. The canopy's inside pane has a 9% tint, so over bright sky or sand a glass pixel changes by more than 0.06 and was counted as cockpit. The number followed the brightness of the world.
2. **Part of it is (b), and it is real: the game's camera sits 0.15 m under the approved camera point.** The PC log says camera height 6.20 m. The approved clip and sheets were filmed from 6.35 m. At 6.20 m the open view is 49.1% (not 54.7%) and the pilot sees only 2.75 degrees below level over the nose (not 6.75).
3. **Nothing blocks the view that is not in the approved design.** No centre bar, no dark pane: the glass lets 91% of the light through by its alpha, 96% measured. What fills the rest of the frame is the panel, coaming and consoles (46.7% at 6.20 m), the two windscreen pillars (4.0%) and the gunsight frame (0.1%).
4. **The fix is one data row and a new gauge.** Camera offset y 0.90 instead of 0.75 for the Trebuchet puts the camera on the approved point. The gauge in this zip measures the open view with the glass made clear, checks the camera height, and proves itself with three controls in the same run.

Measured means measured in the cloud on the delivered model file trebuchet_e2.glb (sha256 1e4ff14d..., the file the PC had), in Godot 4.7.2 (compatibility renderer, 1280 x 720). Nothing here was run in the real game.

## Where the 0.15 m comes from (my error, found today)

My camera point was SEAT_PILOT + [0, 0.45, 0.40] = model (0, 6.35, 14.3), and I wrote that as the game's rule. The game does not use the model's SEAT_PILOT marker. It uses the craft row's `seat` (data/v66/craftw1/craft.json, vulture: [0, 5.45, -13.9], unchanged since the first Vulture) plus `cockpit_eye_offset` from the aim data (default y 0.45). That row sits 0.45 m under the marker.

| What | offset y on the seat row (5.45) | camera height, model frame |
|---|---|---|
| game default | 0.45 | 5.90 |
| the fold today (APPLY item 5 "+0.30", applied in good faith) | 0.75 | 6.20 (the PC log) |
| **approved camera point (the clip of 7 Dec)** | **0.90** | **6.35** |
| APPLY item 5 "+0.15" as I meant it | 1.05 | 6.50 |
| APPLY item 5 "+0.30" as I meant it | 1.20 | 6.65 |

So the "+0.15" and "+0.30" of APPLY item 5 were counted from 6.35, not from the game's default. The note `camera_point_note` in the sockets file has the same wrong wording; its number `camera_point_model_m` [0, 6.35, 14.3] is right. I have not changed any delivered zip (pair rule).

## Per-region breakdown (sight lines on the model, 57,600 lines, fov 85, 16:9)

| camera height m | offset y | open air through glass % | panel, coaming, consoles % | windscreen pillars % | gunsight frame and own nose % | lowest clear line over the nose, degrees below level | to the ceiling m |
|---|---|---|---|---|---|---|---|
| 5.90 | 0.45 | 33.8 | 61.7 | 4.4 | 0.1 | none: the level line ends on the coaming | 1.35 |
| 6.20 | 0.75 | 49.1 | 46.7 | 4.0 | 0.1 | 2.75 | 1.05 |
| 6.35 | 0.90 | 54.7 | 41.3 | 3.7 | 0.2 | 6.75 | 0.90 |
| 6.50 | 1.05 | 58.0 | 36.4 | 4.6 | 1.1 | 11.00 | 0.75 |
| 6.65 | 1.20 | 56.1 | 31.3 | 10.6 | 2.0 | 15.00 | 0.60 |

The same cockpit read by the rebuilt pixel gauge in the cloud (the craft in a bright desert-like world):

| camera height | 7 Dec rule, dim world | 7 Dec rule, normal | 7 Dec rule, bright | v2 (glass made clear) |
|---|---|---|---|---|
| 6.20 m (the fold today) | 17.3% | 24.0% | 32.5% | 49.3% |
| 6.35 m (approved) | 17.3% | 24.0% | 32.1% | 54.9% |

The 7 Dec rule moves by 15 points with the light alone and never reaches the true figure. The PC's 35.2% at 6.20 m belongs to that family. I cannot prove the PC's exact number from here: its two pictures were not saved (the folder logs\e2shots did not exist; v2 makes it). v2 prints both figures on the next run, so the PC log will settle it.

Sampled mask at the game's camera today (6.20 m), as v2 prints it in the log (space = open, # = cockpit):

```
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |##                                                            ##|
mask |####                                                        ####|
mask |#######                                                  #######|
mask |  #######                                              #######  |
mask |    ########                  #   #                 #######     |
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
```

At the approved point (6.35 m):

```
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |                                                                |
mask |###                                                          ###|
mask |######                                                    ######|
mask | ########                                              #########|
mask |    ########          ####################           #######    |
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
mask |################################################################|
```

Pictures: `pictures/mask_today.png`, `mask_approved.png`, `mask_default.png` (blue = open by both rules, orange = glass the 7 Dec rule counted as cockpit, dark = cockpit) and `view_today.png`, `view_approved.png`, `view_default.png`. Sheet: `TRBE2_PIT_V2_phone_1.jpg`.

## What v2 measures (tests/trbe2_smoke/pitview.gd, called by smoke.gd)

- **Where:** while the craft is still parked, right after the draws step (the 7 Dec measure sat after the missiles, in flight at 50 m/s). A still world makes every number exact.
- **From where:** the point of the game's own cockpit camera, with a measure camera fixed to the craft and looking down the nose. A look-driven view in hover or a craft tilted on its gear changes nothing. If the game keeps its own camera current, v2 measures through it and voids the run when it looks more than 3 degrees off the nose.
- **Four frames, 4 frames apart:** D as drawn; H1 the craft out of the picture with its shadow left on the ground; C drawn with every glass pane made clear; H2 as H1.
- **open** = pixels where C equals H1. This is the sight-line figure: 54.9% in the cloud against 54.7% by sight lines.
- **as drawn** = the 7 Dec figure, kept as information.
- **glass light** = brightness through the glass as drawn over brightness with the craft away, on the open pixels. Approved panes: 0.96.
- **camera height** against `cockpit.camera_point_model_m` in the sockets file.
- It prints the mask, the open share of each ninth of the frame, the camera's point in the model's frame, and saves four pictures when TRBE2_SHOTS is set (pit_game_view, pit_drawn, pit_clear_glass, pit_hidden).

## Gates, set from the approved cockpit

| check | passes when | approved cockpit, measured | why this number |
|---|---|---|---|
| PIT | craft drawn (open under 99%, cockpit on 3% or more of the still pixels), open 50% or more, glass light 0.75 or more, under 40% of the frame moving | open 54.9%, cockpit on 45.1%, light 0.96, noise 0.0% | floor 50: 4.9 under the approved view, above the default camera (34.2%) and the fold today (49.3%) |
| PITEYE | camera height within 0.05 m of the approved camera point | 6.35 m | the cause found today; the fold today is 0.15 m off |
| PITREDS | the three controls, taken in the same run, all fail | 3 of 3 fail | every run proves the gauge can fail |

Controls: craft hidden in every frame (the old aim_v58 behaviour); the tinted outside pane drawn on both faces (dark glass: light 0.48); the pilot seat lowered 0.45 m (the game's default camera: open 34.2%, height 5.90 m). `TRBE2_PITRED=1`, `darkglass` or `eye` makes the whole row that control. `TRBE2_PITREDS=off` skips the in-run controls.

## What I am not sure of

- GUESS: that the fold's Trebuchet offset is y 0.75 in the aim data. I worked it out from the PC's 6.20 m and the seat row 5.45; I have not seen the fold's aim data.
- GUESS: that the cockpit camera follows `seat_anchor` every frame, as the 28 Nov aim_v58.gd does. If it does not, the camera-low control reports NOT RUN and the other two still have to fail.
- Not run in the real game. The cloud rig stands in for the game with the same model, the same seat row and offset, and a camera placed the way aim_v58.gd places it. The laptop should run row 05 once before the PC does.
- In fast flight the hidden-craft control can slip through (it read 92.8% open in the cloud at 50 m/s, under the 99% line), which is one reason the measure moved to the parked start.
- The game's HUD is in every frame alike, so HUD pixels over the cockpit count as open. That can only raise the figure a little.
