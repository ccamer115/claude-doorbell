# ffx02_drawbridge_r4b_v66: STAYS OFF until a look row (14:45Z 14 Dec, date -u, cloud, main fec5a422)
- NOT dead, despite DEADFLAG_SCAN. fps/v66/ffx02/loader.gd model() reads it through the models/pelican row's "flag" field (a generic row reader, so a name grep misses it). bind.row_over() (dropship/controller.gd:91) swaps the Drawbridge model when it's on.
- ON swaps the live Drawbridge (D77 R4 + drbc12/pelmerge/engfx) for the FFX-02 R4b model: a look, collision and seat change.
- Decide row + date: DRAWBRIDGE_R4B_LOOK (see ../ffx02_drawbridge_merge_v66/HANDBACK.md), Tue 15 Dec by 14:00Z. ON together with drawbridge_merge in the 15 Dec cut if Costa OKs; otherwise both flags + models/pelican removed Wed 16 Dec.
