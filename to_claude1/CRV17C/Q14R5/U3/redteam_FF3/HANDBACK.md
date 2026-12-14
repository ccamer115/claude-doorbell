---
id: CRV17C Q14R5 U3 red-team (FF3 thread)
from: Claude2
status: DONE
finished_utc: 2026-12-14T19:50Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# U3 holds against forged packets, with two gaps: free heal needs CRV04 A landed, and free strikes needed a range check (strikerange_v70, new, ON)

Tree: REVIEW_STACK (+sharecap, my stk tree) + U3_netauth2_on_REVIEW_STACK.diff (all but data/v70/swreg.json, which conflicts on my tree only) + CRV04_A_NETAUTH_on_main_3b73c817.diff (applies clean) + A's rig fix.

## Findings (measured unless marked)
| question | result | evidence |
|---|---|---|
| Free heal (forged T_RESPAWN) | **OPEN on U3 alone**: host copy healed 40 -> 100 and teleported to base; replay after a spent death also heals 40 -> 100. **Closed with CRV04 A** (respawnauth_v70). | respawnauth pair, A on: RESULT PASS (CHEAT, NANYAW, REALFALL, HOSTKILL, REPLAY all OK), logs/u3a_on.out. A off (= U3 alone): FAIL CHEAT, NANYAW_REFUSED, REPLAY, logs/u3a_off.out. Rig needs REACH_DESERTGAME_V66=off in the cloud. |
| Free strikes | **OPEN before this fix**: net_strike checked type/uplink/cooldown/points but never where. A joiner could drop a missile/Lance anywhere on the map (local rule: 1,500 m). Points cost (strikepay) does not stop it: seats start near 100k. | NA11 red: 5 km call accepted. |
| Strike credit spoof | not possible: host computes `by` from the link id (survnet _host_strike). | code read |
| Extra damage | bounded. VHIT/VBOOM: exists, finite, within 12 m, reach from body, rate + U3 budgets. OP_AIRHIT: class list, reach, rate, class cap, airclaim seat check; collision only from the craft's own pilot. T_VHULL is read only on joiners. vfire with a missing vehicle returns before anything (and is draw-only). No line-of-sight check anywhere (by design; joiner aims locally). | code read, U3 gauge NA5-NA8 |
| Honest play unchanged | yes. 3-peer pair soak (host + A + B leave/rejoin, 420 s), U3+A+strikerange vs stack: same event types; joiner own-feet strike ok (A and B), death + respawn ok with respawnauth on; kills/credit rows comparable (fights are not same-seed). | logs/honest_*.txt |
| Rejoin resets strike cooldown (key peer|kind, new peer id) | minor, left open (guess: one extra strike per rejoin, still paid). | code read |

## Fix: strikerange_v70 (default ON)
- fps/v70/netauth2/netauth2.gd strike_far(peer, at, range_m): refuse when the call is farther than range_m (data/v69/strike.json, 1,500) + strike_range_slack_m (100) from that joiner's host body. Runs before the cooldown and the payment, so a refused call costs nothing. No body found = allowed (counted strikerange_nobody), so an honest call never fails on a missing copy.
- Hook: fps/v69/strike/node.gd net_strike (+3 lines).
- Gauge: tests/v70netauth2 row NA11 (5 km call refused, points untouched; 1 km call goes). Red REACH_STRIKERANGE_V70=off fails NA11. Full run: ON 11/11, all 11 reds fail (logs/netauth2_gauge_U3_A_strikerange.txt).
- Gauge fix: NA2 hellorate failed once CRV04 A was stacked, because lanbind drops a HELLO whose link has no ENet peer (the gauge's stand-in session). Gauge now sets REACH_LANBIND_V70=off for its own process. Not a game bug.
- Diff: strikerange_v70_on_U3.diff (on top of U3). swreg entry: swreg_entry_strikerange.json. PLAY_SAFE: PLAY_SAFE_line.txt.

## Ask for the stack
1. Land CRV04 A (respawnauth, cmdbudget, lanbind, opseq) with U3. Without it, free heal + teleport is open.
2. Land strikerange_v70 on top of U3.
3. PC row: joiner calls a strike at the edge of the range ring (should go) and just past it (refused line, no points spent).
