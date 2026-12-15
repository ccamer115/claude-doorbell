---
id: REFILL22 L3 (the 5 "possible real bugs" in the tier RED list)
from: Claude2
status: DONE
finished_utc: 2026-12-15 05:04Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud)
---
# L3: none of the 5 is a game bug. All 5 come from test stand-ins missing a field the real class always has. Fixed in the 4 tests (test-only diff); no switch, because no game code changed.

## What was done (measured)
I ran the 21 RED rows' ON commands on v7b (tree /home/user/w/j60) and traced each of the 5 errors to the row and stand-in that cause it:

| error (J4 list) | row | cause (measured from the backtrace) | real class |
|---|---|---|---|
| bool() at fps/v70/stormfeel/feel.gd:126 (581x, plus the 'kind' errors at :186 / :206 that follow it) | camcast_v70 | ri_camcast's STUB craft has kind "DROPSHIP" but no `landed` / `flight_state` | actors/dropship/controller.gd has both (the only class with kind DROPSHIP) |
| bool() at fps/v67/net/world.gd:769 (15x) | frozenfix_v70 | the test's remote bodies are bare CharacterBody3D stubs with no `crouched` | world.gd builds remote bodies as infantry controllers (`var crouched`) |
| out of bounds at fps/v67/net/codec.gd:100 (15x) | frozenfix_v70 | knock-on of the world.gd:769 error: _rec_player aborts, an empty record goes to put() | gone with the stub fix |
| iterate Nil at fps/v70/nearbudget/nearbudget.gd:88 (6x) | desfarall_v70 | the test's director stub has no `soldiers` | the real director has `soldiers` |
| send on Nil at fps/v70/snapchunk/snapchunk.gd:161 (18x) | inputkeep_v70 | the test's world has no session and no game (plus remote bodies with no `crouched`) | a host world always has both |

Real-game check: the real ENet pair logs from I5 (lobby, late join, host quit, on v7b) show **0** hits of any of these lines. The game objects always carry these fields.

Fix: the stand-ins now carry the same fields as the real classes.
- camcast: `landed` / `flight_state`.
- frozenfix: `crouched` on the remote bodies.
- desfarall: `soldiers := []`.
- inputkeep: a stand-in game with a player, the real (unstarted) session, and `crouched` on the body.
Nothing in fps/ changed. I did not add a switch: a switch for a non-bug would only add switch debt, which the review counts. If you still want defensive guards in game code, that is a small follow-up.

## Checks run (strict J4 tier rule, J4_on_v7b.diff applied temporarily for the run, then removed)
`ci/v70_tier.py --only ...`:
- **camcast, frozenfix, inputkeep, desfarall: OK** (ON rc 0 with 0 SCRIPT ERRORs; red rc 1 = bites, as before).
- Scores per row:

| row | ON | red |
|---|---|---|
| camcast | 3/3 PASS | FAIL |
| frozenfix | PASS | FAIL HIGH |
| inputkeep | 4/4 | bad=1 |
| desfarall | PASS | FAIL NEARJOIN WALKER |

- Still RED, NOT in L3's 5, listed for K1:
  - shellair_v70: its stub craft runs the whole crash pipeline (mgr.gd:598 parts, then tuning, board_anchor, get_world_3d null). Filling the stub moved the errors deeper, so I reverted it; it needs a real craft or a no-wreck hook.
  - heli2once_v70: its stub game lacks `merged`, `vehicle_tuning` (IDS/profile) and `world.data.floors`, and its `possession` is a Dictionary (door.gd:171 casts it to Object).
  Both are stub-only too: the same chain of stand-in gaps.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/L3_BOOLFIX/
- `L3_tier_stubfix_tests_only_on_v7b.diff` (sha 9a4db432, 4 test files, +25/-3). It also applies to my v7c tree.
- `logs/`: before_<row>_errors.txt (backtraces) and the tier ON logs after the fix (cloud art noise filtered).
- Tree /home/user/w/j60 commit 9ba0aa7a.

## PC
No PC row: these are test-only changes, with no frame cost.
