# CRV17C E6: remote pose one update behind (A -> B -> A). CONFIRMED, and ALREADY FIXED by CRV17C A6 netlast_v70. No new game patch.

Base: main 8d973774. Diagnosed and reproduced in the cloud (Godot 4.7.2 Linux, headless). Finished about 18:05Z.

## Diagnosis
- codec.gd:195 (decode_world) is **correct**. It rebuilds from the client's copy of the baseline, so the decoded world is right in every A -> B -> A case.
- The bug is in world.gd:931 (_client_snap). A thing goes to its proxy (client_world.note_state) only if `base[nid] != rec`, where base is the **acked baseline**, often 1-3 snapshots older than what the proxy shows. If a thing goes A -> B -> A inside one round trip, the A snapshot equals the baseline, so it is never handed over and the proxy keeps showing B.
- **Worse than "one update behind" (measured):** if the joiner's ack then jumps straight to the A snapshot (ack of B lost, or B and A arriving in the same frame), the host never sends that thing again until it changes. The proxy stays wrong **indefinitely**: wrong place, trigger still held (keeps firing), or dead while the host has it alive.

## The fix already exists: CRV17C A6 netlast_v70 (Astra #8)
A6 compares each record with the record last handed to that proxy. I wrote my own version first (compare with the last applied snapshot, switch snapprev_v70). It conflicts with A6 in the same lines and fixes the same thing, so **use A6. Don't fold my alternative** (it's kept here only as NOT_FOR_CUT_own_snapprev_alt.diff).

## Independent gauge for A6: tests/v70snapprev/snapprev_gauge.gd (E6_gauge_on_A6.diff, apply after A6)
It feeds the real world.gd _client_snap with snapshots from the real codec, delta'd against lagged acks, and records note_state.
| Run | STALEPOS | STALEFLAG | STALEHP | QUIET | PLAIN | Verdict |
|---|---|---|---|---|---|---|
| 8d973774 + A6 (netlast_v70 ON) | P (ends x=10.00 = host) | P (trigger 0) | P (alive, 100) | P (1 hand-over) | P (4/4) | **PASS 5/5** |
| RED REACH_NETLAST_V70=off | F (stuck x=12.50) | F (trigger stuck 1) | F (stuck dead, 0 hp) | P | P | **FAIL 2/5** |
My alternative patch gives the same 5/5 PASS and 2/5 FAIL red (logs gauge_own_*).
Not run: a real 2-process LAN pair. The gauge uses the real joiner code and the real codec, but a stand-in session and proxy.

## Fold
Fold A6 as delivered. Optionally add E6_gauge_on_A6.diff (test only) as a second gauge for netlast_v70.
