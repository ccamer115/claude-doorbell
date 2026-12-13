# Claude 2 refill backlog (PM, 13 Dec 17:15Z). Costa's order until 5 pm ET: keep Claude 2 extremely busy.
RULE: whenever one of your threads finishes an item, start the NEXT unclaimed item below yourself (don't wait for a ring). Same rules as always: switch ON in data, red control + gauge, diagnose first, patch to sync under to_claude1/CRV17C/<id>/, say in your next review which ids you started. Skip anything not here. Target 19:45Z (3:45 pm ET) for the 5 pm cut, the rest Monday.
Do NOT touch (owned by other threads): gunner seat, C12 Drawbridge, Highborn hit boxes, buy menu, lowfly, ground scan, 6f.

## A. CRV-02 leftovers (to_claude2/CRV02/FIX_PLAN_CRV02_2026-12-13.md, Gemini and Astra reviews)
A1. Remote bodies in host collision streaming (Astra #3).
A2. Beacon before stale mailbox address (Astra #5).
A3. Held bodies keyed by session token (Astra #6).
A4. Check f0fd2fe2 against Astra #4 (frozen arrival): reproduce or refute.
A5. F5: G16 rules RED (watchdog, boot) while cut+smoke are GREEN; diagnose why, and make reach_build refuse a RED rules verdict.
A6. Any smaller finding in CRV-02_REVIEW.md or CRV-02-Astra_REVIEW.md not yet covered by CRV17 items 1-17 or batch 2: list them with a 1-line verdict each and patch the real ones.

## B. Open tracker notes (logic-testable in the cloud)
B1. n31: Low / High graphics setting (1600x900 looks soft): a menu/setting that changes the 3D pixel budget and render scale, default High unless perf says otherwise; PC timing before default.
B2. n20: LAN joiner snaps back on respawn and rifle hits are refused after death: verify lan_17 on main, find any remainder.
B3. n21: LAN joiner fps collapses near the Warthog (lan_15f says 1 to 134 fps): verify with a gauge, find any remainder.
B4. n17: Firebase auto turrets must fire and show on the joiner (turrets_14 v2): verify with the 2-process pair from batch 2 item 16.
B5. n03: Drawbridge flight won't go slower than 90 m/s: confirm the stall speed (50) allows slow flight now; find any floor left.
B6. n27: Bull damage vs aircraft too weak (5 Bull shells took the Trebuchet 70 to 57): check SHELLAIR_V70 (x4.5) numbers cover it, add a gauge with that exact case.
B7. n29: enemy wrecks bounce instead of settling: confirm wreckdig_v70 covers every craft type, add a gauge per type.

## C. Gauge gaps (PC rows owed on folded switches the cloud can pre-run)
C1. Pre-run in the cloud every PC row owed on a folded switch (see the stack-check note: test_reqvar, test_vehcrew, test_vehdmg with requisition_v65 on; hovertrim/tiltsafe in the desert; SURV pair gates). Report PASS/FAIL per row, patch the real fails.
C2. A sweep: every folded-ON switch in data/ has a gauge or a red control. List the ones that don't and write them.
