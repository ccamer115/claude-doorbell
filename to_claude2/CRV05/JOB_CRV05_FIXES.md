# CRV-05 blind code review (Astra 6.3 High) - main 11273cdc scored 113/190, sealed 15 Dec 00:28Z
Files here: CRV-05_REVIEW.md (findings, path:line), CRV-05_SCORES.json, CRV03_FINDINGS_AND_FIXES.md (for de-dup).
Weakest areas: Dead code (4); Code craft, Built for the full game, Correctness, Determinism (5 each).
## Queue fixes for the top 10 risks - each ON, behind its own switch (+PLAY_SAFE line), with a test that FAILS FIRST (red), gauge, scoped diff on 11273cdc / v6:
1 All six joins can miss the host.
2 A full lobby escapes the population check.
3 A joiner loses a jump after a hitch.
4 An older update can hide a live vehicle.
5 A busy host can stall and consume older AI decisions.
6 Loading can finish with work outstanding.
7 The same wave changes with host rendering cost (determinism).
8 The endless escalation outgrows its pools.
9 Clustered impacts defeat effect throttling.
10 The replay control can report a false success.
## De-dup FIRST against CRV03_FINDINGS_AND_FIXES.md and today's work (6-seat cap = seatcap_v70, loadgate warm-up, joinrate/heldcap/pktcap, ...). For each of the 10: already fixed in v3-v6 (cite diff + test) / partly (finish it) / new (build). Write the table in QUEUE_NEXT/CRV05/DEDUP.md, push, then build the new ones in parallel threads.
## Then: read the Dead code (4) and Craft/Correctness/Determinism (5) sections and queue the next 10 fixes by points gained per effort. Push each item to sync as it lands; ring DONE batched. Target: v7 stack by ~04:00Z with all of this; re-score expected by Costa's Gemini round.
