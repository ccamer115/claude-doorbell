# KILLCREDIT_ON (Costa ruling 14 Dec 11:49Z via Claude1): kill credit ON, killfeed + points go to the joiner

Base: MONDAYSTACK2 combined 24eb0663 (cloud tree = cutbase + that diff; it already holds killcredit AFTER_6F 7a076a8b code, switch was OFF).
Diff: KILLCREDIT_ON_on_MONDAYSTACK2_24eb0663.diff = data only, data/v70/killcredit.json flags.killcredit_v70 false -> true (+ comment updated). `git apply --check` on 24eb0663 = OK.
PLAY_SAFE: PLAY_SAFE_line.txt -> set "REACH_KILLCREDIT_V70=off"
killfeednet_v70 was already ON in 24eb0663 (joiner name in the feed).

## Gauges (cloud, Godot 4.7.2 headless, MEASURED)
| Gauge | ON (data as shipped) | RED (REACH_KILLCREDIT_V70=off) |
|---|---|---|
| tests/v70killcredit/g_killcredit.gd | KILLCREDIT PASS 0 bad (K2, K3, K3SEAT, KREQ 500 pts, K6F, KWIRE) | KILLCREDIT FAIL 4 bad (kills pay the host seat; KREQ 450 buy refused) |
| kcsync_pair.sh (real LAN pair) | KCSYNC PASS (joiner points 50 after kills, buy sent) | KCSYNC FAIL (joiner points 0 after 40 s, buy refused) |
| kf_pair.sh (killfeed, unchanged) | KFJ RESULT PASS (joiner sees "YOU" + other names) | n/a (killfeednet switch not changed) |
Logs: logs/. Not run: laptop/PC pair timing (data-only flip, no frame cost expected: GUESS).
