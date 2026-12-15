# BB2: no other stale-time "too old" refusals; holdclaim_v70 (X5) already covers every joiner hit path. Rig fix for soak tokens.

Status: DONE. Base: v7d + X5 (cloud tree /home/user/w/v7d, commit after 5ea0cd84). 10:45Z 15 Dec. No new game switch was needed.

## Paths checked (host judges something a joiner sent against time or a counter)
| # | path | what it compares | stale with churn? | verdict |
|---|---|---|---|---|
| 1 | world._host_hit (rifle claims) | claim host ms vs host record (64 snaps); >1.5 s = "too old" | YES: claim ms = when a still target last moved | fixed by holdclaim_v70 (X5) |
| 2 | world._o2_check (grenade / shell / craft / ram claims) | same rule, same claim ms (send_hit -> hit_seen_ms) | same | fixed by holdclaim_v70 (same source) |
| 3 | headclaim part check | _host_pos_at(c.ms) | follows 1 | covered |
| 4 | claimtime_v70 | clamps a claim from the future | no | ok |
| 5 | ff3mfix replay (seq\|ms per machine) | key repeats = refused | after a rejoin seq restarts; ms always moves on with holdclaim | ok (see rig note) |
| 6 | joinhit same_burst_ms / ff3mfix recent_pilot | host clock only | no | ok |
| 7 | lanveh "stale vehicle order" (o.id <= last) | per link record; a rejoin = fresh record | no | ok |
| 8 | vehnet _host_drive seq <= last | per seat claim; reset on each new seat claim | no | ok |
| 9 | vehnet _new_fire seq window | per peer, erased on leave; host restart = reset | no | ok |
| 10 | survnet _host_claim (base gun on craft) | craft history last 1.5 s | host appends every tick, still or not | ok |
| 11 | opseq (joiner takes survnet state) | resyncs after 6 stale in a row | no | ok |
| 12 | vehstale (joiner takes vehicle rows) | RESET_MS accepts a new host clock | no | ok |

## Measured (6-player soak, host + 5 joiners, J5 leaves and rejoins, survival fight, cloud)
- 12 min, holdclaim ON (run_two): too old 2 of 164 judged hits (was 75-90% before X5), replayed claim 0.
- 8 min, holdclaim ON + own token per player (run_tok): too old 1 of 115, replayed claim 0. Tokens: 5 different (script.txt last line).
- 3 leftover "too old" claims had ages 4.7 s, 22 s and 40 s (target nid 463, 561, 467). Not traced: about 1-2% of hits. A guess is ids reused for a new soldier, or a proxy that drew nothing new.

## The earlier "replayed claim" floods were a rig artifact
Before X5, 20-min soaks had up to 1,852 "replayed claim" refusals. They ramped late (300+ a minute) while the applied hits stayed flat.
Cause: all cloud test players kept user://net_token_v70.txt in the same folder, so all 5 joiners sent ONE machine token. peerkey then kept one replay record (and one damage budget) for all of them. Each joiner counts seq from 1, and the claim ms was frozen on still targets (the X5 bug), so seq|ms keys from different joiners collided.
A real LAN has one token per PC, so it never had this. After X5 the claim ms moves on anyway.
Rig fix (tests only): tests/v70soak6/s6.sh gives each player machine its own XDG_DATA_HOME, so it has its own token. J5a and J5b share one (the same PC rejoining). S6_SHARED_TOKEN=1 brings back the old shared folder. Diff BB2_s6_token_on_X5.diff (e5e53c09), on top of the X5 tests diff.
Other cloud soak scripts (ps_soak.sh, rj_soak.sh, stack_soak.sh) still share one token. Read their budget and replay counts with that in mind.

## Seen, not BB2 (no time check involved)
run_tok shows 29 "through the world" refusals (the host's line-of-sight ray in _o2_check). They were not in the earlier runs, and J1 that run made 20 craft-gun claims. Worth a look as its own item (craft rounds or grenades judged through terrain?).

## PC rows
None new (X5's still-target pair row covers it).
