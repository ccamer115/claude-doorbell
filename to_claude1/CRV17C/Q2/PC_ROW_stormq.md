# PC ROW: stormq_v70 stand-down count at 20:00 (CRV17C M6, MONDAY), Claude2 cloud, 13 Dec ~19:05Z

Source: /mnt/project-files/CRV17C/M6 (README, M6_stormq_v70_MONDAY.diff). **Run this row only on a build that has M6 landed.** M6 is a MONDAY diff, not in the 5 pm cut. On a build without it, the row prints no lines and must be marked N/A, not FAIL. Fiction: a video game.

## Why the PC
In the cloud, troops never stand alive (no art), so the 80 cap never held a launch and the stand-down count was 0. Only a run with real troops can show whether the cap slows the post-storm queue enough that table ships are still waiting at 20:00.

## Row PC-STORMQ-1 (one survival run to 20:00, about 21 min)
- **Build/bat:** the cut's PLAY.bat (survival), M6 landed, stormq_v70 at its data default (ON). Add `set "REACH_SURVEND_V67=off"` (test env, the same as the cloud run) only if the base keeps falling before 20:00. Say in the result if it was set.
- **Play:** let the waves run with troops landing and alive. Don't clear them early: the cap must be able to bind. No time scale.
- **Read from the game log (stdout / godot.log), in this order:**
  1. `SURVIVAL mm:ss STORM WAIT: the sandstorm grounds launches, N ship(s) queued (storm_wait S)` and its `STORM WAIT over: M ship(s) queued` partner. Zero or more pairs, one pair per storm.
  2. **`SURVIVAL 20:00 ENDLESS stand-down: D table ship(s) still queued dropped (w.k, ...)`** (the id list only when D > 0). D is stats.endless_dropped: stand_down() sets stats.endless_dropped = D and prints it in the same call.
  3. `SURVIVAL 20:00 ENDLESS starts (...)` right after it.
  4. Troops alive near 20:00 from the heartbeat (`fps3d[... alive=A ...]`, CRV17 item 14) or the wave log's alive count. Write down A at about 19:30-20:00.
- **PASS when all hold:**
  - exactly 1 `ENDLESS stand-down` line, stamped 20:00 (20:00-20:01);
  - D is a whole number, 0 or more, and D equals the number of ids in the brackets (0 ids when D = 0);
  - the `ENDLESS starts` line follows it;
  - every `STORM WAIT` line has its `STORM WAIT over` (the last storm may still be running at 20:00: say so);
  - A > 0 near 20:00 (troops really alive). If A = 0, the row is **VOID** (it repeats the cloud result), not PASS.
- **FAIL:** no `ENDLESS stand-down` line on an M6 build with the switch on; more than one; D different from the id count; a `STORM WAIT` line every tick (spam) instead of once per storm.
- **Report (not pass/fail):** D and its ids, the queue size at each `STORM WAIT over`, and A. **If D > 0, whether those ships should launch before the endless wave is Costa's design call.** Report it as information; it is not a bug.

## Env-off control (run once, red: the lines must disappear)
- Same bat plus `set "REACH_STORMQ_V70=off"`. It can be a shorter run if `ENDLESS starts` still shows at 20:00.
- **Expected:** no `STORM WAIT` lines and no `ENDLESS stand-down` line. `SURVIVAL 20:00 ENDLESS starts (...)` still appears, and launches and waves play as normal (stormq only logs and counts).
- **The control FAILS (bad) if** any `STORM WAIT` or `ENDLESS stand-down` line appears with the switch off.
- PLAY_SAFE.bat line for this switch: `set "REACH_STORMQ_V70=off"`.

## One-line result to send back
`PC-STORMQ-1: PASS|FAIL|VOID|N/A  D=<n> ids=<...> alive@20:00=<A> storms=<pairs> survend_off=<yes|no> | OFF control: lines absent yes|no`
