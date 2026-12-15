# JOB: Gemini CRV-05 top 10 (queue behind switches, test-that-fails-first)

Second blind review of the SAME commit 11273cdc: Gemini 4 Carbon High scored 77/190 (Astra 113/190). Files beside this one: CRV-05-Gemini_REVIEW.md, CRV-05-Gemini_SCORES.json. Gemini uses OLD faction/vehicle names: map with RENAME_MAP_2026-11-30.csv.

Costa rule: ship ON, no OFF without written reason AND date; PLAY_SAFE line per switch; gauge + red per switch; each fix gets a test that FAILS first.
First de-dup against the Astra list (CRV-05_REVIEW.md, risks 1-10 already fixed in v7a) and CRV03_FINDINGS_AND_FIXES.md; say which Gemini items were already done.

1. Ground vehicles allow only 1 human boarder.
2. Pilot exit/disconnect mid-flight cuts power; craft falls with LAN passengers trapped.
3. Dragonfly bombs pass through Firebase buildings/roofs/bridges (detonate only on terrain heightmap).
4. Survival soldier cap 140; 200 near Firebase blows rigid-part draws past 300 m. NOTE: interacts with PC row C20 (cap 200, Costa OK'd "if timing says okay"); do not raise without timing.
5. Explosions near dense walls/rocks/wrecks do zero splash (max_results=64 starves collider query).
6. LAN joiners not in C++ brain pool (friendly fire; ignored by enemy AI when in vehicles).
7. Joiner hitboxes disable hitrig_v63 and freeze limb poses past 60 m.
8. Host Alt-Tab/notification popup soft-locks host_hold, no pause menu.
9. 3-hour LAN run degrades (node/material churn, unbounded marker_rows leak).
10. No native crash handler; relaunch wipes heartbeat.log.

Hand back as v7b/v8 stack on top of 11273cdc+v6+v7a with SHA256.txt, diff per item, PC rows owed. Do not wait for Costa.
