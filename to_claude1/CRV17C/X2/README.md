# X2: review of M8 drivewall2 + S2 wreckdig/B7 + PC diff-03, together

**Tree.** git worktree at baa61dff (6151ba46 + main 895bbfae + I5 v3 + N1 v1), then M8 `M8_drivewall2_v70_on_v3.diff`, then S2 `S2_wreckdig_B7_on_v3_main_N1_N1b.diff`, then `diff03_bool_on_8d973774.diff`. All three applied cleanly.
N1b = N1 v1 + M8. The files that N1b touches are identical in this tree and in a tree built from v3 + N1b; the only differences are in vehnet.gd, and they come from diff-03.
The review was done on Sun 13 Dec, cloud. Fiction: a video game.

**Headline.** I found nothing that crashes a host or desyncs a joiner.
- One Medium: diff-03 has no switch. It also changes how boarding works offline.
- Six Low findings.
- The three gauges, run on the combined tree, behave as their authors say.

## Checks run on the combined tree (measured)
| Check | Result |
|---|---|
| `--import` (whole project, parse) | rc 0, 0 parse errors, 0 SCRIPT ERROR |
| tests/v70drivewall/drivewall2.gd, data default (ON) | RESULT PASS rows=4, held=3 |
| same, `REACH_DRIVEWALL2_V70=off` (red) | RESULT FAIL rows=4 (CROSS, UNDERX), held=0 |
| tests/v70wreckdig/test_wreckdig.gd, data default (ON) | WRECKDIG: PASS. Medium and large: 0 bounces. Small skid: 1 bounce, 1.65 m. Lich air dug in 0.90 m |
| same, `REACH_WRECKDIG_V70=off` (red) | WRECKDIG: FAIL. Up to 7 bounces, 16.4 m rebound |
| tests/v70/diff03/probe_landednull.gd | 0 SCRIPT ERROR. blocked=true, boardable=false, pick={}, may_board=false |
| scratch project: `String(null)` in Godot 4.7.2 | SCRIPT ERROR "Nonexistent 'String' constructor"; the function stops |

Logs are in `logs/`. They were run with `logs/x2run.sh`: isolated XDG and settings, `--fixed-fps 60`, Dummy audio.

## Findings by severity
Line numbers are in the combined tree.

### High
None found.

### Medium
**M-1. diff-03 has no switch, and it changes offline boarding.**
- No `data/v70/*.json` flag gates any diff-03 hunk, there is no env red, and there is no PLAY_SAFE line. That breaks the switch rule.
- The changes reach single-player as well as LAN, because `fps/v66/bfflight/doorseat.gd:67 _boardable` is used by `pick()` (doorseat.gd:94) offline.
- Compared with before, an offline door boarding is now refused when any of these is true:
  1. The craft's airdmg state is not "ok" (doorseat.gd:71). For example, a dead-stick ("disabled") craft that belly-landed and stopped.
  2. The craft is moving faster than 1.5 m/s (doorseat.gd:82).
  3. rolltakeoff says the craft is `rolling` (doorseat.gd:73).
  4. The craft is landed but neither parked nor settle-resting, and fewer than 2 gear rays touch (doorseat.gd:89).
- The `bayexit.at_rest()` path has been removed.
- `vehnet._blocked_craft` (vehnet.gd:271) now uses the same rule. On LAN, the host's seat and ride checks follow it.
- Items 1 and 4 may be what was intended. They are still unswitched feel and rule changes.
- Fix: put diff-03 behind `seatbool_v70`, with the env red `REACH_SEATBOOL_V70=off`. The `bool()` to `== true` swaps need no switch. A smaller alternative is to keep the old `_boardable` body as the switch-off path.

### Low
**L-1. M8: the print and ray in `anchor()` run on every refused packet, before the correction-window throttle.**
- `vehnet.gd:944` calls `drivewall2.anchor()`. That function runs DriveWall `_under` and `_wall` (a physics ray) and prints (`drivewall2.gd:34`) on every refused drive state.
- The `corr_until_ms` throttle only covers vehnet.gd:950-954.
- So a hostile joiner flooding bad states gets the host one ray plus one log line per packet. This is the same flood shape as in the P5 red team.
- Fix: print only when `now >= corr_until_ms`, or count it. The ray is fine.

**L-2. diff-03 `board.gd:37`: `String(v.get("kind"))` raises a SCRIPT ERROR on a body that has no `kind`.**
- Measured in 4.7.2: `String(null)` gives "Nonexistent 'String' constructor".
- This is the same class of bug as the `bool(null)` that diff-03 itself fixes.
- Today every class with `can_exit()` declares `kind` (turret_station, dropship, rover, vehicle_v58 inherited, elephantaa seat), so the bug is latent.
- The `v != null` test on line 37 is dead code, because line 34 already called `v.can_exit()`.
- Fix: `str(v.get("kind"))`, or `v.get("kind") == "DROPSHIP"`.

**L-3. S2: a large wreck digs in 0.90 m (the cap; the Lich air run measured 0.90).**
- `data/v70/wreckdig.json` says the cap is "kept shallow so the hull stays crouch-enterable".
- The crouch rule is about 1.0 m. A large hull with a low side door or ramp could end up partly below grade at 0.9 m.
- This is a guess. It was not checked on a real model, because the cloud has no art.
- Suggestion: a laptop look at a downed Lich, or a 0.6 m cap.

**L-4. M8: `drivewall2.gd:28-30` calls DriveWall's private `_under` and `_wall`.**
- A later edit to drivewall.gd could break M8 without warning.
- drivewall2.gd's header says it does this on purpose, to avoid touching DriveWall's gauge counters.

**L-5. M8 edge case: a refused craft whose airdmg state is not "ok" is not re-placed.**
- The host tick skips placement for such a craft, so the copy stays wherever it was. It is not moved to `last_ok`.
- That only matters for a joiner driving a craft that is being shot down.

**L-6. diff-03 `client_world.gd:265`: each `_label()` connects a new `visibility_changed` lambda.**
- `_label` is called once per proxy spawn (line 245), so connections only pile up if a proxy node is reused across spawns.
- The lambda guards a freed label with `is_instance_valid(l)`, so this cannot crash, only leak.

### Info (checked, no finding)
- **M8 re-anchor.** `d.pos = last_ok`. The host tick (around vehnet.gd:407) places the copy before `_send_snap`, so the correction snapshot carries the safe position.
- **S2 switch-off path.**
  - Every `WD.*` hook returns its default or does nothing when the switch is off or the hull is untagged. The red shows the old numbers exactly.
  - `_flag` is cached after the first read. Gauges use `force`.
  - `e.base_y` is set after `settle()` in both places (mgr.gd:893 and 1311), and `_nav_add` runs after the dig.
- **S2 networking.**
  - S2 adds no net message.
  - The dig depth is local to whichever machine runs the crash manager's wreck. vehnet syncs hull HP and the wreck flag only (VHULL).
  - Both bats need the same `REACH_WRECKDIG_V70` value. I did not check whether a joiner runs its own wreck roll.
- **diff-03 door.gd:380-388 and squad_pilot.gd:61.** They read `vehnet.node.riders`, which is filled only on the host; stale riders are pruned at vehnet.gd:437. door.gd uses it only on the AI-soldier branch, so a joiner's own claim is not refused by its own entry.
- **diff-03 vehnet.gd:603 (an improvement).** `_door_taken_after_ai_yield` now runs after the distance, wreck and row checks. So AI crew are no longer pulled out, and their job dropped (vehnet.gd:286 `_drop_job`, guarded for a null mgr), for a claim that is then refused.
- **diff-03 vehnet.gd:570.** Removing `settle_j97` on a seat take is intended (settle stops holding the craft once someone drives it).

## Files
- README.md (this file)
- logs/: probe.log, dw2_on.log, dw2_off.log, wd_on.log, wd_off.log, string_null_check.gd/.log, x2run.sh
- SHA256.txt
