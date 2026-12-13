| row | target | today | F2 | F3 | F4 | F5 | ALL_noF4 | ALL |
|---|---|---|---|---|---|---|---|---|
| F1 tank-passable share of the 1,000 m arc | <= 0.6 | 0.994 | 0.995 | 0.994 | 0.993 | 0.994 | 0.994 | 0.994 |
| F1 tank-passable share of the 1,400 m arc | <= 0.7 | 0.986 | 0.987 | 0.986 | 0.986 | 0.986 | 0.987 | 0.987 |
| F1 vehicle gaps >= 28 m on the 1,000 m arc (gates) | 6-12 | **6** | 5 | **7** | **8** | **6** | **6** | **7** |
| F1 distinct least-cost tank paths from 16 bearings | <= 8 | 15 | 15 | 15 | 15 | 15 | 15 | 15 |
| F1 quadrants with a long-safe tank path (>= 1.3 x straight) | >= 3 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| F1 narrowest tank path p10 width (vehicle narrows rule) | >= 28.0 | 16.000 | 17.889 | 16.000 | 16.000 | 16.000 | 16.000 | 16.000 |
| F2 rocks within 10 m of a foot route vs land share | <= 0.5 | 2.767 | **0.307** | 2.767 | 2.767 | 2.749 | **0.305** | **0.305** |
| F2 rocks within 25 m of a tank path vs land share | <= 0.4 | 1.076 | **0.307** | 1.089 | 1.058 | 1.070 | **0.359** | 0.413 |
| F3 top rock mesh share | <= 0.25 | 0.468 | 0.468 | **0.195** | 0.468 | 0.465 | **0.190** | **0.190** |
| F3 distinct rock sizes | >= 200 | 9 | 9 | **1758** | 9 | 9 | **1749** | **1749** |
| F3 rocks in the 1.6-2.2 m stand class | >= 400 | 0 | 0 | **2462** | 0 | 0 | **2488** | **2488** |
| F4 cover hops > 54 m (6 s sprint) on foot routes | <= 0.1 | 0.237 | 0.434 | 0.237 | **0.025** | 0.237 | 0.434 | 0.189 |
| F4 worst cover hop on a foot route (m) | <= 120.0 | 556.000 | 756.000 | 556.000 | 502.000 | 556.000 | 756.000 | 600.000 |
| F4 p90 cover hop (m) | <= 60.0 | 124.000 | 231.600 | 124.000 | **28.000** | 124.000 | 231.600 | 82.000 |
| F5 landmark nearest-neighbour spacing, median (m) | <= 300.0 | 408.092 | 408.092 | 408.092 | 408.092 | **275.585** | **275.585** | **275.585** |
| F5 landmarks visible within 1.5 km, p10 of spots | >= 3 | 1.000 | 1.000 | 1.000 | 1.000 | 2.000 | 2.000 | 2.000 |
| F6 sightline rays past 400 m | <= 0.12 | 0.236 | 0.240 | 0.237 | 0.228 | 0.234 | 0.235 | 0.229 |
| F6 sightline median (m), keep in 120-250 | 120.0-250.0 | **202.000** | **206.000** | **202.000** | **198.000** | **200.000** | **202.000** | **198.000** |
| F6 open share (64 m blocks < 3 objects), keep 60-75 % | 0.6-0.75 | **0.727** | **0.736** | **0.727** | **0.702** | **0.724** | **0.733** | **0.706** |
| RW second level within 30 m, share of fight ground | 0.2-0.3 | 0.060 | 0.060 | 0.060 | 0.060 | 0.066 | 0.066 | 0.066 |
| RW pocket sectors with second level >= 0.40 (need >= 2) | >= 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| RW sector A (open vehicle sector) second level | <= 0.15 | **0.006** | **0.006** | **0.006** | **0.006** | **0.014** | **0.014** | **0.014** |
| RW tank-passable share of the 1,000 m circle | <= 0.6 | 0.994 | 0.995 | 0.994 | 0.993 | 0.994 | 0.994 | 0.994 |
| RW distinct least-cost tank paths from 16 bearings | <= 8 | 15 | 15 | 15 | 15 | 15 | 15 | 15 |
| RW sightline rays past 400 m | <= 0.12 | 0.236 | 0.240 | 0.237 | 0.228 | 0.234 | 0.235 | 0.229 |

After the T5 move (13 Dec ~20:15Z). Pre-move outputs: q1_preT5/.

today: F1 FAIL (1/6); F2 FAIL (0/2); F3 FAIL (0/4); F4 FAIL (0/3); F5 FAIL (0/2); F6 FAIL (2/3); RW FAIL (1/6)

F2: F1 FAIL (0/6); F2 PASS (2/2); F3 FAIL (0/4); F4 FAIL (0/3); F5 FAIL (0/2); F6 FAIL (2/3); RW FAIL (1/6)

F3: F1 FAIL (1/6); F2 FAIL (0/2); F3 PASS (4/4); F4 FAIL (0/3); F5 FAIL (0/2); F6 FAIL (2/3); RW FAIL (1/6)

F4: F1 FAIL (1/6); F2 FAIL (0/2); F3 FAIL (0/4); F4 FAIL (2/3); F5 FAIL (0/2); F6 FAIL (2/3); RW FAIL (1/6)

F5: F1 FAIL (1/6); F2 FAIL (0/2); F3 FAIL (0/4); F4 FAIL (0/3); F5 FAIL (1/2); F6 FAIL (2/3); RW FAIL (1/6)

ALL_noF4: F1 FAIL (1/6); F2 PASS (2/2); F3 PASS (4/4); F4 FAIL (0/3); F5 FAIL (1/2); F6 FAIL (2/3); RW FAIL (1/6)

ALL: F1 FAIL (1/6); F2 FAIL (1/2); F3 PASS (4/4); F4 FAIL (0/3); F5 FAIL (1/2); F6 FAIL (2/3); RW FAIL (1/6)
