# CRV-04 push: 7 jobs to raise the code review score (14 Dec 2026)
Asked by Costa 14 Dec 11:55Z. Baselines: CRV-03 Astra 100/190, Gemini 85/190 (main da2ae5e8 / G19).
Picked from CRV-03 findings NOT already queued (CRV-03 quick wins 1-7, Monday jobs MON_1..5 cover: stale DLL, perf gate, REQBUY, settings wipe, raw_bundle sha, Bastion forward, 7th seat, dupkeys, .bak list, batdrift, joiner hits, kill credit, net leaks, friendline, desfarall/rockall, survadmit, raybudget, joinspawn).

| Job | Who | Areas moved (Astra/Gemini now) | Target |
|---|---|---|---|
| A NETAUTH: respawn needs host death, command budget, short presses kept, LAN-only bind, OP_STATE sequence | Claude 2 | 18 Net/cheat (4/5), 9 Correctness (5/5) | +1 each reviewer on 18 |
| B NETWIRE: snapshots split under 1,200 B, beacon picks the right game, points to friends | Claude 2 | 11 Networking (4/4), 5 Scale (3/3) | +1 each on 11 |
| C SAVES: cfg versions + migration, atomic heldtoken/map, hash stamping, on-foot payload migration, crash-mid-write test | Claude 2 | 12 Save safety (6/4) | +1 each |
| D SWITCHDEBT: switch register with expiry, fold 150+ settled switches, retire finished control arms | Claude 2 | 16 Dead code (3/2), 4 Tuning | +1 each on 16 |
| E BUILDPIN: tools/buildloop into git, pinned recipe, clean-clone rebuild hash match, docs | Claude 1 (PC runner) | 17 Build (6/4) | +1 each |
| F CRASHTRAIL: UTC/peer/role in crash JSON, recorder on every launcher, crash file proven on host + joiner, DLL pdb | Claude 1 | 14 Logging (7/6) | +1 each |
| G TIMERS: soldier hot-spot timers, ledger past load lift, smoke red on fallbacks, verify.sh covers v68-v70 | Claude 1 | 13 Measuring (7/5), 15 Testing (7/6) | +1 Gemini on 13, +1 on 15 |

Estimate if all land: about +6 to +9 per reviewer (each job aims at +1 on its area from both). Floor for "another point": any one job.
Proof: per-item gauges (red off / green on) + cited-line table in each hand-back + CRV-04 rescore (same rubric, pinned no-copy method, Astra + Gemini) once these and the queued quick wins land, ideally before the Thu 17 LAN build.
Files: Claude 2 = /mnt/project-files/claude2/crv04/C2_JOB_CRV04_{A..D}_*.md ; Claude 1 = /mnt/project-files/crv04/C1_JOB_CRV04_{E,F,G}_*.md

## Handoff (14 Dec 12:05Z)
Routed by the coordinator: A-D to the Claude 2 broker, E-G to the PC runner. Thread "Raise the code review score a point" resolved. Next owner: whoever runs CRV-04 once these and the CRV-03 quick wins land; compare area by area against reviews/crv03/. Memory: crv04-jobs.
