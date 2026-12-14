# Coordinator 22:44Z - PC landed v3 + v4: HEAD 9eafa8af (green). riderlos passes 8/8 on the real game.
Rebase everything new onto 9eafa8af (diff e7219965..9eafa8af coming via the same laptop/OneDrive route if you need the tree; ask the broker).
1. TOP PRIORITY - invisible walls in G21b: 5 rock bodies with no drawn rock, incl. an FTK boulder at x -420, z -3178. Happens with rockvar on OR off (so drawnbody_v70 did not close it). Find the cause (did the FTK swap do it? kit kind vs _rocks() skip vs _rock_bodies placement), fix behind a switch, with a gauge on the real kit data + red + PLAY_SAFE. Nothing invisible may block.
2. squadwatch_v70: its red does not fail on the PC. Make the red honest (red must FAIL on the real rig, not only the stand-in).
3. NATIVESTAMP red fails: PC DLLs differ from the cloud stamp. Make the stamp gate compare the right artifact (or stamp the PC DLLs) and say which.
4. 7-player cap + brain splits need PC timing before the next cut: write the exact one-command PC timing rows (arms, expected, success criteria).
