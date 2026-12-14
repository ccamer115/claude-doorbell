# T2 unbounded-growth scan: ranked list (Claude2 cloud, 14 Dec 2026)

Tree: PC main fec5a422 + REVIEW_STACK_on_fec5a422.diff (136 commits) + caps_v70 + tilecap_v70 (both from R3_17_HOSTMEM, not yet in the stack).
Method: tools/v70/growscan/growscan.py (static: a member Array/Dictionary with an append / keyed store and no erase, clear, pop, resize, slice,
reassign or bounding helper on ANY path, in the same file or from outside) over fps/ + client/ = 506 members flagged (1,272 more grow but have a
shrink somewhere). Each flagged member in the game's live paths was read by hand. Rates come from the R3_17 deep-scan soak (host + joiner,
survival, MEMORY_STATIC, logs in QUEUE_NEXT/R3_17_HOSTMEM/ff3_arms/deep*.txt) where it measured them; otherwise they are GUESSES from the code
path and say so.

Not redone (already capped today): squad.gd pending (sharecap_v70), squad_v58 tracks + surv _stale_mark (caps_v70), terrain_collide
_shape_cache (tilecap_v70), effects particles (MAX_PARTICLES), squad_v58 pending_orders (measured, not a grower). Already bounded by other
switches: world.gd view_by_shift / view_err / view_err_best / host_cost_ms + vehnet view_err (netcap_v70, ON in the stack, 100k-sample cap),
world.gd shots_sent / shots_rx (netring_v70), world.gd hit_log (400), world.gd ids + surv/crash log_rows + crowd maps (reapcap_v70),
names.gd _cache (plateaus), survdrop shot_log (400).

## Fixed in growcap_v70 (default ON, PLAY_SAFE `set "REACH_GROWCAP_V70=off"`)

| rank | G | where | what grows | rate | fix |
|---|---|---|---|---|---|
| 1 | G11 | fps/v68/perf68/perf68_node.gd shadow_list + veh_seen | one row per mesh part of every vehicle ever seen (shadowcut_v68, ON), and the vehicles; freed parts are skipped but kept, and the walk's per-frame count is size/15, so dead rows also cost CPU | 267 parts / 50 vehicles at t 40 s of survival; grows with every pad buy, drop and wave craft (GUESS rate; soak below) | at each wrap of the walk drop rows of freed parts and freed vehicle keys; live rows keep their order |
| 2 | G1 | fps/merge02/director.gd kills | [time, killer, victim, team, gun] per soldier death, cleared only on director reset | MEASURED +1,518 rows / 8 min (R3_17 deep scan), ~11k rows/h | keep newest 20,000 (cut at 25,000); only tests read it (.size() deltas of short rounds) |
| 3 | G6 | fps/v58/arms_v58.gd seen_dead | soldier instance id -> true, per soldier death | MEASURED +253 / 8 min | erase keys of freed soldiers every 10 s (the check reads only valid soldiers) |
| 4 | G8 | fps/v58/b8rest_v58.gd last_muzzle | shooter id -> clock, per NPC shooter ever (ids rise every wave) | GUESS ~ one per spawned soldier | erase entries >= npc_muzzle_gap_s old every 10 s (they answer like no entry; _clock only grows) |
| 5 | G2 | fps/v65/vfx2/host.gd ledger | {id, kind, t} per vehicle-gun shot start and impact; nobody reads it | GUESS: 2 rows per vehicle shot (Beetle guns, tank shells) | keep newest 4,000 |
| 6 | G3 | fps/v58/squad_v58.gd log_lines (static) | every SQUAD_* line this process (incl. per-soldier SIDESTEP / UNSTICK / GUARD_SPOT) | GUESS | keep newest 20,000 |
| 7 | G12 | fps/v66/crash/mgr.gd disabled_fx | craft instance id -> smoke timers, per disabled craft (bomber waves) | GUESS ~ one per downed craft | erase keys of freed crafts every 10 s |
| 8 | G7 | fps/v58/arms_v58.gd _v59_run | weapon-drop tag instance id -> frames, per drop tag ever placed | GUESS | erase keys of freed tags every 10 s |
| 9 | G5 | fps/v66/vehsweep/missiles.gd log_rows (static) | launch + hit/burst row per missile; nobody reads it | GUESS | keep newest 2,000 |
| 10 | G9 | fps/systems/state_guard.gd last_good | vehicle instance id -> Transform3D, per craft ever | GUESS small | erase keys of freed vehicles every 10 s |
| 11 | G10 | fps/v66/desert/tacmap3d.gd vside | vehicle instance id -> [side, air], per vehicle ever on the tactical map | GUESS small | erase keys of freed vehicles every 10 s |
| 12 | G4 | fps/v66/bfflight/squad_pilot.gd log_lines (static) | every squad-pilot line this process | GUESS small | keep newest 20,000 |

## Real but small, NOT fixed (follow-ups, in the gate baseline as FOLLOW-UP rows)

| rank | where | what grows | why not now |
|---|---|---|---|
| 13 | fps/v67/net/session.gd round_trips | one float per ping reply for the whole session (~1/s per peer) | net file owned by the netcap thread; ~30 KB/h per peer |
| 14 | fps/merge02/spread_v571.gd cool_until | soldier id -> cooldown end, per soldier ever spread | ~1 float per soldier; prune_older fits (same shape as G8) |
| 15 | fps/merge02/squad.gd speaker_last | soldier id -> last bark clock | ~1 float per barking soldier |
| 16 | fps/v66/floorwalk/vehfoot.gd _last | body -> last foot point | vehfoot path idle in survival (flag retired) |
| 17 | fps/v67/hudimp/hudimp.gd _reload_max | driver seat instance id -> longest reload | one float per seat ever driven |
| 18 | fps/v66/desert/tacorders.gd orders_log | one row per tactical-map order | player-paced, a few per minute |
| 19-20 | fps/v66/desert/walline.gd lowered_log / raised_log | one row per wall lower / raise | rare events |

## Limits of the static scan (said plainly)
- It cannot see a shrink that exists but is never reached at run time (the squad.pending bug: deliver() existed, the owned path skipped it).
  Soaks with a deep scan cover that (T3 owns the per-mode soaks). growscan.py prints those as has_shrink.
- Collections grown from another file (`game.foo[k] = v`) are not attributed to the owner; outside shrink ops are matched by member name
  anywhere in the tree, so a same-named member elsewhere can hide one.
- client/ (the older space game) is scanned in the report but not gated; its growers are resource caches keyed by asset path.
