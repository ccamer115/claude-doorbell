# N14 loglevel_v70 (REFILL29 S10, N2 NONE leftover, review F98), Claude2 cloud, 15 Dec
Fiction: a video game. Base: v7c + N11 + N11_B2 + N13 (apply in that order). Diff N14_loglevel_on_v7c_N11_B2_N13.diff. Switch loglevel_v70 ON.
PLAY_SAFE: PLAY_SAFE_11273cdc_v7c_O1_N13_N14.bat (= N13 bat + `set "REACH_LOGLEVEL_V70=off"`).

## What ships
- NEW fps/v70/loglevel/loglevel.gd (LogV70, a static preload, not an autoload): d/i/w/e + verdict (never gated). Level set once: env REACH_LOG_LEVEL=d|i|w|e, else data "i" (every line that printed before still prints, word for word). Every line also goes into a 64-line decisions ring.
- 43 raw print( in fps/v67/net (world, session, boot, beacon) and fps/v67/survival/surv.gd -> LogV70.i (same text).
- client/diagnostics/recorder.gd crash_dump: try_lock for the trail and the CRASH heartbeat line (a held lock used to hang the dump for ever: no file), plus "decisions" in the crash JSON. Off: the blocking lock as before.
## Not done from the item
Gauge verdicts across the older gauges still use print (only the new gauge uses LogV70.verdict); converting every gauge is churn with no play effect. Other lanes' prints (fps/v68+, director) not converted yet.
## Checks
tests/v70loglevel/run.sh GREEN: TRYLOCK (dump written in 10 ms with another thread holding the lock), LEVEL, DEFAULT, DECISIONS, SITES; red arm: TRYLOCK no file in 3 s, LEVEL/DEFAULT/DECISIONS FAIL. Gates green except the same 2 pre-existing dupkeys rows (pool_max, wait_s).
