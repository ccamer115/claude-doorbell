# crashfix_v68 v1: a Disabled parked craft no longer skids off (package for Claude 1)

Fiction: Project Reach is a video game. Built 10 Dec 2026 by a cloud thread ("Stop disabled parked craft skidding off").
Anchors read from the V68 fold2 tree (PC `Experiments\x_v68fold2_2026-12-07\source`, via the Linux runner cache). **Cloud only: Godot 4.7.2 headless, real desert, real craft. Not run on the PC.**

## The bug (found by the amalair thread)
A parked craft Disabled by stray fire (or anything) moves off at speed and crushes whoever is near.
- **Cause 1, every parked craft:** the dead stick's first tick (`fps/v66/crash/deadstick.gd` `tick`, path model) seeds the glide at 0.8 x the craft's glide speed (Bombard 71 m/s) and sets the velocity before the ground test. A craft that counts as grounded does blow up where it stands (`mgr.on_touchdown` "grounded", Costa 27 Nov), but `_to_wreck` starts the hull's roll with `c.velocity`: the wreck slides **189.5 m at 55 m/s** (roll cap).
- **Cause 2, a craft whose gear rays miss** (pool-parked, or stood a little high: supports 0, landed false, flight state "flight", not ticked): `dsground_v68` says "not on the ground", so it gets the crash-landing judge at 0.19 of top speed: a belly skid at **74.6 m/s, 477 m, 1 soldier crushed**. That is the amalair fixture's "73 m/s".

## What it does (switch `dspark_v68`, data `data/v68/crashfix.json`, default OFF; env `REACH_DSPARK_V68=on|off` wins)
1. A craft at rest (under 1 m/s) whose lowest gear is within 1.2 m of the ground counts as on the ground when it is Disabled (`ground_gap_m`).
2. A craft Disabled on the ground goes straight to the touchdown on its first disabled tick with no speed: no glide start.
3. The hull it leaves has no speed (safety net for any other path into the "grounded" branch).
Result: it blows up where it stands and becomes a crashed hull, as Costa ruled 27 Nov. The blast (radius 10 m, 140 damage) still hurts people right next to it; that is the existing rule, not a skid.

Red controls: env-free, `--control=noground`, `--control=nostill+noparked` (gauge only).

## Files
- New: `fps/v68/crashfix/crashfix.gd`, `data/v68/crashfix.json`, `tests/v68crashfix/crashfix_gauge.gd`.
- Hooks (insert-only, 5 lines): `fps/v66/crash/deadstick.gd` (preload; after the `s.ds_grounded =` line; before `s.t_disabled += dt`), `fps/v66/crash/mgr.gd` (preload; after the `grounded_blew` log row).

## Apply
```
python -I tools\patch_crashfix_v68.py <V68 source dir> --check
python -I tools\patch_crashfix_v68.py <V68 source dir>            # backs up *.crashfix_v68.bak, hooks, copies files\
python -I tools\patch_crashfix_v68.py <V68 source dir> --revert   # byte-identical put-back (checked by md5 in the cloud)
```

## Cloud results 10 Dec (results-2026-12-10/, rows_cloud.json; env = V68_PLAY.bat + REACH_SURVIVAL_V67=off)
| row | dspark | result | numbers |
|---|---|---|---|
| park | on | PASS (want PASS) | 4 supports, moved 0.0 m, grounded, roll 0, crushed 0 |
| park | off | FAIL (want FAIL) | moved 189.5 m, wreck roll 55 m/s |
| park | on, nostill+noparked | FAIL (want FAIL) | moved 189.5 m |
| parkhigh | on | PASS (want PASS) | 0 supports, moved 0.0 m, grounded, crushed 0 |
| parkhigh | off | FAIL (want FAIL) | belly skid 74.6 m/s, moved 477 m, crushed 1 |
| parkhigh | on, noground | FAIL (want FAIL) | same as off |

## PC rows (owed)
- C1 `--check` then apply in a test copy of the current V68 tree; `--revert` byte-identical.
- C2 Gauge on the PC tree, same 6 rows (`godot --headless --fixed-fps 60 --path . --script res://tests/v68crashfix/crashfix_gauge.gd -- --row=park|parkhigh [--control=...]`, env REACH_SURVIVAL_V67=off + REACH_DSPARK_V68=on|off). Want: the table above.
- C3 amalair v2 fixture with the squad back at the OLD spot (25 m from the parked Longsword) and `REACH_DSPARK_V68=on`: 0 fixture soldiers crushed.
- C4 Core gate with the switch off (OFF = before). No per-tick cost when no craft is Disabled (only runs on a disabled craft's first tick), so no frame-time row needed beyond the core gate.
- C5 Costa in play: shoot a parked craft until Disabled; it blows up on its stand and stays there.

## Not crash-system bugs (for the fly-in thread)
The fly-in's "unhurt 40 deg nose-in at 117 m/s did not crash" and "pad Drawbridge reads 0 supports" both come from **flyin_v69 seating the survival-cleared Drawbridge**. With survival on, `survclear_v67` puts every parked craft away (hidden, collision layers 0, `PROCESS_MODE_DISABLED`, so the body and its craft-proxy stand-in are removed from the physics space) at a pool slot (2400, 2700) on uneven ground. The fly-in picks that one and never calls `survpad.restore()`. Probe: `placed ... pm=4 can=false survclear=true layer=0 mask=0`, stand-in `space=RID(0)`; its move_and_slide moves 0 m with 0 contacts, so it freezes 20 m up and the STUCK rule crawls it down unhurt. **In the play bats the fly-in craft would be invisible.**
With `survpad.restore(craft)` before the seat (test-only line in a scratch copy): the same nose-in is a V58 HIT at 79 m/s (hull 1400 -> 716, crawl); with `gscrape_v68` applied and on as well it is a **fatal touchdown** through the crash system, as Costa ruled (ground scrape "hard hit = crash system"). The restored craft is still at the pool slot, where the ground under its four feet differs by ~0.5 m, so seat entry still reads 0 supports; the fly-in should restore it AND stand it on its own pad (`fly.home`) before the seat. A vertical-settle fix (padsettle) was built and dropped: it cannot give 4 supports on that ground and has no other real case.
