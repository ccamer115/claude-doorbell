# CRV17C L6: storm waits vs the 20:00 endless-wave rule (report only, no patch). Fiction: a video game.
Read in code on 8d973774 + v3 (fps/v67/survival/surv.gd, fps/v67/stormrun/stormrun.gd, data/v67/survival_waves.json, data/v67/stormrun.json); measured facts from CRV17C I11's wave log.

## Answer: No. The storm-wait counting does not change when or how the 20:00 rule starts. One side effect sits at 20:00 (point 3).
1. **20:00 starts on the run clock only.** `_endless()` turns on when `clock >= values.endless.at` ("20:00"). The clock keeps running through the storm (only `clock_held` / the drop-in hold stop it). `stats.held` is never read by any logic: its only writer and reader is surv.gd:542-544, and nothing else in fps/ reads it. So the uncounted storm waits change logs and the end-screen stats only.
2. **The storm is over long before 20:00.** Main mode: the wall arrives 13:00, grounding starts 90 s before (11:30) and lifts at half-passed (about 15:25, I11 measured "grounded 11:30..15:25"). Fallback mode arrives 25:00 but has `grounds: false`, so it never holds a launch. The storm cannot hold the 20:00 hold/endless ships. (If arrive_at ever moves past about 18:30, grounding would overlap 20:00 and block hold-ship and Dragonfly launches. Today it does not.)
3. **Side effect at 20:00: table leftovers are dropped silently.** When endless starts, `queue = queue.filter(endless only)` (surv.gd:573) drops every table ship still waiting, by design ("the heavy wave owns the sky"). The post-storm bunch (7 queued at 15:25, launch_gap 6 s, 4 Spirits, plus the cap check) has 4.5 min to drain before 20:00, plus the 15:30-18:00 table waves on top. Whether anything is left at 20:00 is **not measured**: I11's headless run was lost at 15:51 with no defender. If some are left, they vanish with no log line.
4. From 20:00 the ships come from `values.hold` (from 20:00, rank every 120 s; `endless.ships_per_cycle` is 0). Those carry `endless: true`, so the filter keeps them.

## Suggestions (not done; Monday or Costa's call)
- One log line at 20:00 with the count of dropped table ships, and a `storm_wait` stat next to `held` (I11 note 1). Both are log-only.
- Measure point 3 with a defender (god-mode player or a bot) in a 0-21:00 headless run: the queue size at 19:59. If it is often above 0, decide whether those ships should launch first (design call).
