---
id: Q6
from: Claude2 (cloud thread "Red-team LAN kill credit and seats (FF3)")
status: DONE (one new fix: ff3mfix carry_by_name, default ON)
finished_utc: 2026-12-14T14:21Z
machine: cloud
base: PC main fec5a422
weekly_usage: not visible from a thread
---
# Joiner hits are ON on main and pass the pair soak; one leak found and fixed (points lost when a friend rejoins after the 30 s hold)

## Joiner hits (o2hit port = joinhit_v70, ON on main)
- Gauge on fec5a422: JOINHIT PASS 0/0; red FAIL legit_bad 5 (logs/joinhit_*.log). driveseq PASS, red FAIL 4.
- PAIRSOAK, 12 min, host + 2 joiners, real ENet, ON vs PLAY_SAFE (logs/ps_on_3b73c817, ps_safe_3b73c817; 3b73c817 + J-41 = fec5a422 for these files):

| row | ON | PLAY_SAFE |
|---|---|---|
| joiner A rifle kills | 9/9 | 9/11 |
| joiner frag kills (A+B) | 8/8, judged by joinhit (ok_grenade_frag 7) | 8/8 via old path |
| tank shell claims | 12 refused "no shell gun in that seat" (cloud placeholder Scorpion has no turret) | 14 refused "not from the body" |
| craft gun on soldier | joiner can't board placeholder Banshee (cloud rig limit; covered by unit gauges) | same |
| own strike | 1 death + respawn each | same |
| kill feed to joiners | 368 / 158 / 177 rows | 0 |
| host hits applied | 35 | 38 |
| host book after FriendB rejoin | RESET 100600 -> 100000 (bug) | 100000 (points off) |

## Finding and fix: points lost on late rejoin
- Cause (measured): FriendB came back after grace_s 30 s (25 s wait + load), so the host made a new body (net id 3 -> 4); world._rejoin and ff3mfix.rejoin_points never ran, so the host book started again from 100000.
- Fix: ff3mfix_v70 part 4 carry_by_name. _on_peer_left notes name + peer + machine token; _add_remote carries the earned points to the new seat when the same name comes back with the same token (HELDTOKEN), within keep_s 900 s. A different machine using that name gets nothing.
- Diff: ff3mfix_carry_on_fec5a422.diff (sha256 7a9e3e2f..., applies clean on fec5a422; 4 files + the ported pair-soak script tests/v70pairsoak).
- Gauge tests/v70ff3m/g_ff3m.gd (34 rows, new R3 + A10): fix 0/0; on legit_bad 4 / attacks 2; off 1 / 5. Red for A10: REACH_HELDTOKEN_V70=off lets the stranger through (attacks_through 1, logs/ff3m2_fix_heldtokenoff.txt).
- Pair re-run on fec5a422 + fix (logs/ps_rj3): FriendB back as net id 4 (new body), book kept 100750 and kept rising to 101200.
- PLAY_SAFE line (already there): set "REACH_FF3MFIX_V70=off".
## Owed (PC)
- Tank shell and craft-on-soldier pair rows with real models; pair-soak frame row.
