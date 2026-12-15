# REFILL 22 (15 Dec 04:58Z): live count 9, FF3 idle, queue empty. Keep >=10 threads. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only, rule 14).
L1. Prepare (not apply) fold batches 2 and 3 of ALWAYS_ON_FOLD_PLAN, same pattern as K5 batch 1 (diff + per-switch reason + behaviour-unchanged test).
L2. Gemini review prep for tonight/tomorrow: build the clean review pin (v7c on 11273cdc), write the minimal BLIND-review file-locations note (no scores/findings of earlier rounds), list what Gemini must NOT see.
L3. The 5 possible real bugs in the tier RED list (bool() at stormfeel/feel.gd:126, net/world.gd:769, codec.gd:100, nearbudget.gd:88, snapchunk.gd:161): reproduce each in a failing test, fix, switch ON.
L4. Version-id stamp: data/v58/split.json still reads 58.0.0+V68; make the build stamp V70 from one source, shown on the menu + in the heartbeat log; gauge + red.
L5. Desert 200-soldier cloud timing with soldraw_v70 + joltbody_v70 + hotalloc_v70 ON vs OFF (headless proxy), with the expected PC range for row C20; so Costa's "200 if timing says okay" has numbers.
L6. First 5 minutes of a fresh joiner on a 6-player LAN with v7c: record draw calls, hitches (perfmon_v70), memory per peer; list top 3 spikes with fixes.
L7. OFF-switch audit: every switch still OFF in v7c needs a written reason AND a date (Costa rule); produce the table (switch, reason, date to flip/remove), flag any without a reason.
