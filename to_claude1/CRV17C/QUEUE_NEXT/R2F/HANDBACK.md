---
id: R2F (QUEUE_NEXT refill 2 item F)
from: Claude2 (cloud thread "Red-team LAN kill credit and seats (FF3)")
status: DONE (one leak fixed, default ON; one open memory finding for the PC)
finished_utc: 2026-12-14T15:32Z
machine: cloud
base: PC main fec5a422 (+ Q6 ff3mfix carry_by_name, 7a9e3e2f)
weekly_usage: not visible from a thread
---
# Joiner drop/rejoin soak, 3 joiners x 20 cycles: seats, tokens and points clean; rejoined players' Marines were orphaned (fixed)

## What ran (measured, cloud, real ENet on 127.0.0.1)
tests/v70pairsoak/rj_soak.sh <on|safe> <port> 20: host + Rj1/Rj2/Rj3. Each cycle a joiner joins, fires, buys a Marine team, boards (Rj1 Scorpion, Rj2 Warthog, both LEAVE WHILE SEATED), leaves; waits alternate 8 s (back inside the 30 s hold) and 40 s (after it: new body). Host prints PSH LEAK every 20 s.
60 joins + 60 leaves per arm. ON arm: 35 back inside the hold, 25 after it.

| end of soak (all joiners gone) | ON (data defaults + fix) | PLAY_SAFE (ff3mfix, heldtoken, killcredit, joinhit, ... off) |
|---|---|---|
| vehicle seats / riders / drive held for gone peers | 0 / 0 / 0 (max seen during: 0) | 0 / 0 / 0 |
| roster tokens after all left | 0 | 0 |
| held bodies 30 s after last leave | 1-2, then 0 (hold expires) | 2, then 0 |
| points book seats (net:*) | 3 (one per name; points carried 57 times) | 51 (a fresh seat per rejoin) |
| joiner Marines alive | 36 under 3 ids (12 cap each, 51 carries) | 159 under 45 ids (orphans) |
| Marine teams made | 23 (rest refused at the 12 cap) | 45 |
| host nodes / objects | 22,183 / 46,575 | 27,163 / 52,896 |
| host static memory start -> end | 785 -> 2,056 MB | 793 -> 2,586 MB |

## Finding 1 (fixed): a rejoined player's Marines were orphaned
marinelan_v70 tags each joiner Marine with the joiner's peer id. A rejoin always brings a new peer id, so his team stayed under the old id: followlan stopped trailing him, the 12-Marine cap started over, and every rejoin + buy added a team (PLAY_SAFE: 159 alive under 45 ids after 60 rejoins).
Fix: ff3mfix_v70 part 5 carry_marines (on the same two rejoin paths as the points carry: world._rejoin inside the hold, carry_by_name after it) calls marinelan.carry(game, old, new): re-tags the live Marines and renames the net_marines_<old> squad when the new id has none. marinelan.gd gains that one static function only (no behaviour change unless called).
Gauge tests/v70ff3m/g_ff3m.gd (36 rows, new R4 + A11): fix 0/0; on arm legit_bad 5 / attacks 2 (R4 FAILS = red); off 2/5.
PLAY_SAFE line (same switch): set "REACH_FF3MFIX_V70=off"
Diffs: r2f_marines_carry_on_top_of_q6.diff (fefccab5, apply after Q6 7a9e3e2f) or ff3mfix_q6_r2f_cumulative_on_fec5a422.diff (d5b24ca3, Q6 + R2F in one, applies clean on fec5a422). Also adds tests/v70pairsoak/rj_soak.sh and the PS_FAST/sit/marines steps + PSH LEAK line in ps_soak.gd.

## Finding 2 (open, PC row): host memory grows through a long LAN session
Static memory rises ~0.7 MB/s in BOTH arms while node and object counts stay flat (ON 20,077 -> 22,183 nodes). Not caused by the fix (PLAY_SAFE grows more, from its orphan Marines). Source not found in the cloud: world.gd's per-tick arrays are bounded (netcap ON trims view_err/view_by_shift, hist erased, shots_sent ring). Cloud runs also log ~195k SCRIPT ERROR lines from placeholder models, which may be part of it.
PC row that settles it: host + 1 joiner that never leaves, 30 min, Performance MEMORY_STATIC every minute, vs the same with rj_soak.sh. If both grow alike it is not rejoin-driven.

## Small notes (not fixed)
- session._last_rx keeps one entry per peer id ever seen (60 after 60 joins): an int per join, harmless.
- A joiner who never comes back leaves his Marines holding their last post (marinelan's design note). Not changed.
- Seated leave: Scorpion/Warthog seats were released every time (seats_gone 0); 7 of 40 sit attempts found no vehicle near (the host parks them by whoever is in).

## Owed on the PC
Finding 2 memory row; a real-model rejoin with a Millipede/Scorpion crew (cloud uses placeholder soldiers).
