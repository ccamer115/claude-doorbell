# Q13 frame-cost rows (Costa 14 Dec 02:08Z: a before and after on the frame rate). PC owed. Fiction: a video game.
Apply 01-04 on 3b73c817 first. One Godot at a time. Arms: ALL_OFF (the 3 env =off) / AIDIFF / AIPULSE / AITELLS / ALL_ON, same seed, ABAB.

| # | row | difficulty | pass = |
|---|---|---|---|
| 1 | AIBUDGET-DESERT (`bash tests/v66desert/aibudget_desert.sh`) at 100 soldiers | Standard (desert has no difficulty) | p95 of each ON arm within 0.5 ms of ALL_OFF |
| 2 | `bash tests/v70aibench/time_rows.sh <godot>` desert skirmish seed 2 at 100 and 200 (J-23 rows, add the 3 env) | Standard | same |
| 3 | Survival 200 (the 6c profile row, mean 34 ms) ALL_OFF vs ALL_ON | `REACH_SURVIVAL_DIFFICULTY=hard` AND standard | mean within 0.5 ms. Hard is the one to watch: aidiff fires more (more shots/tracers), aitells berserk adds bursts |

Cloud micro row (tests/v70aibench/q13_micro.gd, logs/micro.txt; NOT AIBUDGET: no soldier tick, sight or nav): brain._fire_control on 200 stand-in Amalgam soldiers, 3 runs each, best of 3 x 120,000 calls:
- OFF 7.44 / 8.13 / 8.33 us per call, ON 7.76 / 9.90 / 6.99 us per call. The difference is inside the run-to-run noise (+/- 1 us); the hooks add a cached field read and 2-3 static calls per call (guess <= 0.1 ms per frame at 200).
- aipulse tick: ~10 us per second of play at 200 soldiers (host only, 1 Hz); off 0.3 us.
- The real cost is behavioural, not the hooks: on Hard/Legend the Elites spend more time on the trigger (gauge: Standard 1,462 < Hard 1,792 < Legend 2,086 trigger ticks per minute), so more shots and tracers. That is what row 3 must measure.
