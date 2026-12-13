# CRV17C K8: Costa's playtest notes n01-n34, status on v3 (cloud, 13 Dec ~18:55Z, v2 of this table). Fiction: a video game.
Note text and tracker status/fixed_in: Claude1's tracker copy NOTES_n01_n34_2026-12-13T1820Z.md (this folder). "Covered by" and "In v3/main" are checked in the tree (8d973774 + I5 v3 content; main 895bbfae adds shellair_v70), not taken from READMEs.
**Depends on wreckdig_v70 (stack-check d245499c, not in the v3 diff):** n29 and n33 rows below. Lanes Claude 2 must not touch are marked "hands off".

| Note | Costa's note (short) | Tracker | Covered by (cloud work) | Gauge result (cloud) | In v3 / main, ON? | Rows still owed |
|---|---|---|---|---|---|---|
| n01 | Drop-in spawns far away, not high up | open | FLYIN_HITCH (hitch only) | first-play hitch ~1.0 s -> 0.3 s, red sweep FAIL. The spawn place/height itself is NOT addressed | flyhitch in v3, ON | the spawn-height ask needs its own item |
| n02 | Reached base in 5-7 s, not ~40 s (check the 40 s math) | open | FLYIN_HITCH timeline | no 5-7 s stall left; the 40 s estimate was not re-derived | - | re-derive the 40 s figure (design/PM) |
| n03 | Drawbridge won't fly slower than 90 m/s | open | CRV17C B5 | slow flight works on main (old 0.4 x top floor overridden by stallflight) | main | PC hand check |
| n04 | No stall when climbing | fixed (G16_0935) | - | - | main | - |
| n05 | Nose down: no speed gain | fixed (G16_0935) | - | - | main | - |
| n06 | Flight -> hover: altitude locks, momentum lost | fixed (G16_0935, Z-only) | - | - | main (Z-hover hint in flyin data, in code) | - |
| n07 | Drawbridge exit teleports to the back | fixed (bayexit) | - | - | main | - |
| n08 | Survival clock starts only on leaving the vehicle | prog (G16b) | N18 diff 02 | - | main 8d973774: dropin.holding_clock() in code | PC confirm |
| n09 | Trebuchet: hold Space, dies within a second | open | hovertrim_v68 + tiltsafe_v68 (LIFTOFF_CHECK, CRV17C C1) | **desert: Trebuchet hover PASS, upsets 0**; lab 4/4 PASS; red notrim FAIL (515-550 upsets) | main, ON | 30 Hz row; PC hand check with real art |
| n10 | Small MAD flyers: Space tap, camera pans down, blows up | open | same as n09 | **desert: Moth, Crossbow, Ballista PASS, upsets 0** | main, ON | same |
| n11 | Crossbow forward flight tops out ~30 m/s | open (awaiting word) | RB-A25 boost rows; CRV17B 15 boostfx_v70 | - | boost rows on main (falcon row in boost.json, in code); boostfx in v3 ON | PC hand check |
| n12 | Delete the big gray survival turrets | fixed | - | - | main | - |
| n13 | Firebase turrets should have different real weapons | fixed | - | - | main | - |
| n14 | LAN: joiner vanishes when entering a vehicle | open (awaiting word) | N18 diff 03 / land-lan-3 | - | main: parked-or-landed-or-resting checks (vehnet.gd:273), in code | real LAN pair |
| n15 | LAN: joiners refused seats / pad vehicles; door gun | open | N18 diff 03; CRV17C E4 seatrace_v70 | E4 gauge (E4 folder) | main + E4 in v3 ON | real LAN pair |
| n16 | LAN: host name tag missing on the joiner | open | N18 diff 03 | - | main: Label3D parented to the soldier model (client_world.gd ~262), in code | real LAN pair |
| n17 | LAN: Firebase auto turrets fire and show on the joiner | open | CRV17 2 aatgt_v70, CRV17C B4 (parked) | in-process PASS (missile turns 23 deg); pair SKIP (no turrets without art) | aatgt in v3, ON | laptop/PC pair with Anvil art |
| n18 | Storm stutter on the laptop | open | 04F (PC), CRV17B 12 stormwarm_v70 | stormwarm gauge | 04F NOT in main 895bbfae (PC lane); stormwarm in v3 ON | laptop ABAB |
| n19 | Hitch when an Amalgam ship explodes | fixed | - | - | main | - |
| n20 | LAN: joiner snaps back on respawn; hits refused after death | open | CRV17C B2 respawnsync_v70 | LOCAL row OFF FAIL / ON PASS; HOSTKILL OK | v3, ON | real LAN pair |
| n21 | LAN: joiner fps ~1 near the Warthog | open | CRV17C B3 (gauge only) | lan_15f fix holds, no remainder | main | laptop joiner row near a Warthog |
| n22 | Hover on ground: hold Ctrl 3 s to shut engines off | prog (engoff_01) | G16_REGPACK engoff | engoff PASS 7/7; red FAIL | main (afebea85) | PC hand check |
| n23 | Drawbridge / Crossbow forward flight weak (~50 m/s, stalls) | prog (fl_01) | G16_REGPACK oomph | oomph x3 PASS; red FAIL | main | PC hand check |
| n24 | Hover belly hit at 25 m/s does no damage | prog (fl_01) | G16_REGPACK hithover | hithover x2 PASS; red FAIL | main | PC hand check |
| n25 | Flight: nose-down ground touch backs the craft up (assist) | prog (fl_01) | G16_REGPACK hitplane | hitplane x2 PASS; red FAIL | main | PC hand check |
| n26 | Buy menu shows old pictures | prog (buy_01/02 on PC) | hands off (buy menu) | stack check: cards hidden until pictures are rendered | PC lane | PC |
| n27 | Bull vs aircraft too weak (70 -> 57 after 5 shells) | prog | SHELLAIR_V70, CRV17C B6 | ON: down on shell 4; x1.0 reproduces 57 | main 895bbfae, ON | PC hand check |
| n28 | Trebuchet lags when flying low | prog | hands off (lowfly) | - | - | owner thread |
| n29 | Enemy wrecks bounce instead of settling | prog | **wreckdig_v70 (stack-check d245499c)**, CRV17C B7 | B7: every craft type in a class table, gauge per type | **NOT in the v3 diff** (no fps/v70/wreckdig in the v3 tree) | lands with stack-check; PC |
| n30 | Gunner seat (gunship chin guns) | prog | hands off (gunner seat) | - | - | owner thread |
| n31 | Low / High graphics setting | prog | PC runner (B1 removed) | - | PC lane, not in v3 | PC timing |
| n32 | Drawbridge stall speed 50 m/s | prog (approved 17:34Z) | CRV17C B5 dbstall50_v70 | B5 gauge | v3, ON (data/v70/dbstall50.json true; pilot recovery part OFF by design) | PC hand check |
| n33 | Small craft bounce too high (~8 m) | prog (bounce sim) | B7 bounce sim / K9, **on wreckdig_v70** | pending B7 bounce-sim report | not in v3 | K9 rerun after the B7 data diff |
| n34 | City building doors and windows open and passable | prog (elsewhere) | another thread | - | - | owner thread |

Count: 8 fixed (tracker), 18 with cloud work mapped here, 4 hands-off lanes (n26, n28, n30, n31 PC), 2 open asks with no item yet (n01 spawn height, n02 the 40 s figure).
Also in v3 from the CRV-02 review (no note number): A1 remotewatch_v70 (a joiner far from the host keeps its ground; real LAN pair ON PASS / red FAIL), A6 netlast_v70 (a remote no longer sticks one pose behind).
