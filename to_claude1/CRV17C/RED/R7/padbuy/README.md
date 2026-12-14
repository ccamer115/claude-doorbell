# R7 c2-reh row n15 pad buy (0,0,0): CLOSED, not a game bug on 3b73c817 (cloud stand-in artifact, cause measured, red reproduces it)
Fiction: a video game.

## Hand-back line
R7 n15 pad-buy (0,0,0): **CLOSED (no code change).** On PC main 3b73c817 a joiner's pad buy works in a real ENet pair: the host makes the Scorpion on pad D-L2 (-59, 118), the joiner's copy stands at the same spot (0.0 m apart), and the joiner ends up in the driver seat. The 13 Dec rehearsal's (0,0,0) came from the cloud tree having NO Scorpion model file: the vehicle's setup hit "Cannot call method 'instantiate' on a null value" before it placed itself, so it stayed at the origin (that SCRIPT ERROR is the line right before "LANVEH host: REQ_scorpion_1 made ... at (0,0,0)" in LANREHEARSAL/logs/lr_on/host.txt). Taking the model file away again reproduces (0,0,0) exactly.

## Measured (cloud, real ENet host + headless joiner on 127.0.0.1, SURVIVAL_JOIN.bat env, tree 3b73c817)
| arm | host: made at | host: pad | joiner copy | joiner seated | verdict |
|---|---|---|---|---|---|
| ON (stand-in Scorpion model present) | (-59, 1, 118), settles at (-59, -50, 117) | D-L2 (-59, -50, 118), 0.0 m | same spot, 0.0 m | yes, driver | PB-POS host PASS, PB-POS joiner PASS, PB-BOARD PASS |
| RED (Scorpion_R5.glb removed) | (0, 0, 0) | D-L2, 131.5 m away | (0, 0, 0) | yes | PB-POS host **FAIL** = red bites |
(The cloud ground is a flat stand-in at y -50, so y numbers mean nothing; x/z are real.)

## Real-build risk
Only if a vehicle model is missing from a packed build. Not seen in any PC/laptop log. No guard added (would hide a missing-asset bug instead of showing it).

## Files
- `padbuy_gauge_on_main_3b73c817.diff`: test-only, tests/v70padbuy/pb.gd + pb.sh (`GODOT=... tests/v70padbuy/pb.sh <label> <port>`). Touches no game file.
- logs/pb_on.txt, logs/pb_red_nomodel.txt.

## Eye check owed (Costa / laptop, G20 play)
The laptop joiner buys a Scorpion at the vehicle pad: it appears on the pad and the laptop player gets in.
