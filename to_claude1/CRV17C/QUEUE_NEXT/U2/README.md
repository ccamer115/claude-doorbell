# U2 (refill 30): netred2 dropped RELIABLE joiner packets after ENet delivered them -> relkeep_v70 ON
Claude2 cloud, 15 Dec. Tree 11273cdc + v6v7c (a9510084) + I6/L6/N4 test commits. Fiction: a video game.

## The bug (reproduced first)
W4's pktrate_v70 / pktcap_v70 (fps/v70/netred2/netred2.gd, called from session.gd pump) judge every joiner packet AFTER ENet handed it over.
A packet over the budget (400/s, bank 800) or over 4,096 bytes was `continue`d unread, reliable or not. ENet will never send a delivered
reliable packet again, so the host silently lost it and the two sides stopped agreeing (a chat line, a buy, a seat claim, a hit, a REQ order...).
Failing test, real ENet on 127.0.0.1 (tests/v70relkeep/g_relkeep.gd, before the fix): a burst of 1,200 small reliable packets -> 817 read,
383 lost, sequence broken, link kept; a 4,000 reliable flood -> 827 read, 3,173+ lost silently, link kept; a 10 KB reliable packet -> dropped, link kept.

## The fix: relkeep_v70 (default ON, data/v70/netred2.json; env REACH_RELKEEP_V70=off = the old drop)
- session.gd pump asks `peer.get_packet_mode()` before `get_packet()` (the mode of the next packet).
- Reliable + over the rate: not dropped; it waits in a per-joiner queue (session `_rel_q`), read first and in order on later pumps as the
  bucket refills (NetRed2.take). Later reliable packets from that joiner queue behind it (order kept). No token is spent while it waits.
- Queue over rel_defer_max (1,024) = a reliable flood: the link is CLOSED with a reason ("sent more reliable packets than the host can read").
- Reliable + over pkt_max_bytes: the link is closed at once ("sent a reliable packet too big to read"). An honest joiner's biggest packet is
  < 1 KB (netred2 _doc: 32-input T_INPUT ~360 B, 200-char chat <= 830 B).
- Unreliable packets: exactly the old pktcap / pktrate behaviour (dropped).
- The queue is cleared on peer leave, on a kick and on stop(). Cost: one get_packet_mode() call per packet; the queue is empty in honest play.

## Checks
- tests/v70relkeep/run.sh GREEN: ON 4/4 (RK1 burst 1,200/1,200 in order, deferred peak 390, link kept; RK2 4,000 flood -> link closed;
  RK3 10 KB reliable -> closed, 10 KB unreliable -> dropped, link kept; RK4 3,000 unreliable at ~6,000/s -> 1,043 read, link kept).
  Red (REACH_RELKEEP_V70=off): RK1 812 read out of order, RK2 3,558 reliable dropped silently, RK3 link stays -> FAIL 3 rows.
  RK4 with REACH_PKTRATE_V70=off: 3,000 read -> FAIL (the rate limit still bites unreliable floods).
- tests/v70netred2/run.sh GREEN, every one of its 5 reds still fails its own row. Its NR3/NR4 floods now send UNRELIABLE packets (the only kind
  those limits drop now), one-go bursts spread over frames because ENet's own unreliable window drops a 3,000 one-go burst (256 read).
- Real pair: see STATUS.md (N4 rehearsal, 3 players, relkeep ON).
- Gates: swreg GREEN, playsafe 282 switches GREEN (bat below), hdr GREEN, swdoc GREEN, u5scan, deadcode, ticklint GREEN. dupkeys RED on 2
  groups that are not this change (pool_max hotalloc/longrun, wait_s autorejoin) - pre-existing on the v7c tree.

## Files
- u2_relkeep_on_v7c.diff: fps/v67/net/session.gd, fps/v70/netred2/netred2.gd, data/v70/netred2.json (flag + rel_defer_max + _doc_relkeep),
  data/v70/swreg.json (relkeep_v70 next to pktrate_v70), tests/v70relkeep/{g_relkeep.gd,run.sh}, tests/v70netred2/g_netred2.gd, docs/v70_switches.md
  and 3 regenerated headers (hostlost/orbitalopen/perfmon: test lists from the earlier I6/L6/N4 commits).
- PLAY_SAFE_11273cdc_v7c_relkeep.bat = v7c bat + `set "REACH_RELKEEP_V70=off"` after the PKTRATE line. For v7d: add the same one line.
## PC row: none needed for the logic; the N4 rehearsal on the PC covers it (any "NETRED2 host:" line from an honest joiner = a finding).
