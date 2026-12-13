# REFILL 24 ROCKCELL table: rock-layer draws and LOD0 triangles per view, candidates vs N2 (cloud, lavapipe, real desert_game_node _rocks())

Each cell: draws (visible + shadow) / triangles (visible + shadow). [vs N2] is the difference to the N2 control in the same view. The 5 FF2 views, same soldier count as FF2 (0 soldiers: the cloud has no soldier art). Stand-in rocks carry the manifest triangle counts and have no LODs, so triangles are LOD0 upper bounds. F4 = STEP3_R1 v32 (657 boulders); v33 has 638, about 1 % fewer.

### rock set: today (27357 rocks)

| candidate | MultiMesh nodes | anvil_pad_N | anvil_pad_SE | ring_mid_E_in | ring_edge_SW_in | anvil_overview_NE | worst view draws | worst view tris |
|---|---|---|---|---|---|---|---|---|
| today (2,048 m, hard 900 m) | 244 | 41 d (41+0 sh) / 0.30 M t [vs N2 -102 d, -1.16 M] | 53 d (52+1 sh) / 0.84 M t [vs N2 -142 d, -2.48 M] | 57 d (55+2 sh) / 0.55 M t [vs N2 -103 d, -1.73 M] | 84 d (68+16 sh) / 8.11 M t [vs N2 -94 d, +6.22 M] | 40 d (40+0 sh) / 0.30 M t [vs N2 -79 d, -1.06 M] | **84** | **8.11 M** |
| N2 control (256 m, cell SELF fade) | 4785 | 143 d (106+37 sh) / 1.46 M t | 195 d (126+69 sh) / 3.32 M t | 160 d (123+37 sh) / 2.27 M t | 178 d (138+40 sh) / 1.89 M t | 119 d (98+21 sh) / 1.36 M t | **195** | **3.32 M** |
| cand 1: 512 m + per-rock fade | 1561 | 107 d (75+32 sh) / 3.03 M t [vs N2 -36 d, +1.57 M] | 111 d (79+32 sh) / 4.18 M t [vs N2 -84 d, +0.86 M] | 118 d (90+28 sh) / 3.57 M t [vs N2 -42 d, +1.30 M] | 121 d (96+25 sh) / 2.74 M t [vs N2 -57 d, +0.85 M] | 106 d (68+38 sh) / 3.62 M t [vs N2 -13 d, +2.26 M] | **121** | **4.18 M** |
| cand 2: 1,024 m + per-rock fade | 568 | 78 d (54+24 sh) / 6.11 M t [vs N2 -65 d, +4.65 M] | 88 d (69+19 sh) / 7.53 M t [vs N2 -107 d, +4.21 M] | 99 d (73+26 sh) / 8.39 M t [vs N2 -61 d, +6.11 M] | 116 d (79+37 sh) / 6.17 M t [vs N2 -62 d, +4.28 M] | 87 d (55+32 sh) / 8.75 M t [vs N2 -32 d, +7.39 M] | **116** | **8.75 M** |

### rock set: F4 (28014 rocks)

| candidate | MultiMesh nodes | anvil_pad_N | anvil_pad_SE | ring_mid_E_in | ring_edge_SW_in | anvil_overview_NE | worst view draws | worst view tris |
|---|---|---|---|---|---|---|---|---|
| today (2,048 m, hard 900 m) | 244 | 41 d (41+0 sh) / 0.30 M t [vs N2 -109 d, -1.56 M] | 53 d (52+1 sh) / 0.84 M t [vs N2 -145 d, -2.70 M] | 57 d (55+2 sh) / 0.55 M t [vs N2 -106 d, -1.91 M] | 84 d (68+16 sh) / 9.04 M t [vs N2 -98 d, +7.06 M] | 40 d (40+0 sh) / 0.30 M t [vs N2 -81 d, -1.22 M] | **84** | **9.04 M** |
| N2 control (256 m, cell SELF fade) | 4798 | 150 d (110+40 sh) / 1.86 M t | 198 d (126+72 sh) / 3.54 M t | 163 d (126+37 sh) / 2.46 M t | 182 d (141+41 sh) / 1.98 M t | 121 d (100+21 sh) / 1.52 M t | **198** | **3.54 M** |
| cand 1: 512 m + per-rock fade | 1561 | 108 d (75+33 sh) / 3.55 M t [vs N2 -42 d, +1.69 M] | 112 d (79+33 sh) / 4.52 M t [vs N2 -86 d, +0.98 M] | 118 d (90+28 sh) / 3.87 M t [vs N2 -45 d, +1.41 M] | 121 d (96+25 sh) / 2.92 M t [vs N2 -61 d, +0.94 M] | 108 d (70+38 sh) / 4.08 M t [vs N2 -13 d, +2.55 M] | **121** | **4.52 M** |
| cand 2: 1,024 m + per-rock fade | 568 | 78 d (54+24 sh) / 7.06 M t [vs N2 -72 d, +5.20 M] | 88 d (69+19 sh) / 8.13 M t [vs N2 -110 d, +4.60 M] | 99 d (73+26 sh) / 9.41 M t [vs N2 -64 d, +6.95 M] | 116 d (79+37 sh) / 6.69 M t [vs N2 -66 d, +4.71 M] | 87 d (55+32 sh) / 9.85 M t [vs N2 -34 d, +8.33 M] | **116** | **9.85 M** |

### rock set: RS (29401 rocks)

| candidate | MultiMesh nodes | anvil_pad_N | anvil_pad_SE | ring_mid_E_in | ring_edge_SW_in | anvil_overview_NE | worst view draws | worst view tris |
|---|---|---|---|---|---|---|---|---|
| today (2,048 m, hard 900 m) | 268 | 46 d (42+4 sh) / 0.60 M t [vs N2 -147 d, -1.14 M] | 73 d (56+17 sh) / 6.46 M t [vs N2 -265 d, +1.14 M] | 97 d (63+34 sh) / 7.43 M t [vs N2 -169 d, +3.66 M] | 99 d (71+28 sh) / 12.13 M t [vs N2 -142 d, +9.29 M] | 40 d (40+0 sh) / 0.30 M t [vs N2 -119 d, -1.39 M] | **99** | **12.13 M** |
| N2 control (256 m, cell SELF fade) | 5253 | 193 d (143+50 sh) / 1.73 M t | 338 d (226+112 sh) / 5.31 M t | 266 d (184+82 sh) / 3.77 M t | 241 d (186+55 sh) / 2.85 M t | 159 d (135+24 sh) / 1.69 M t | **338** | **5.31 M** |
| cand 1: 512 m + per-rock fade | 1765 | 165 d (118+47 sh) / 3.66 M t [vs N2 -28 d, +1.93 M] | 210 d (138+72 sh) / 7.36 M t [vs N2 -128 d, +2.05 M] | 236 d (165+71 sh) / 7.27 M t [vs N2 -30 d, +3.50 M] | 196 d (161+35 sh) / 4.83 M t [vs N2 -45 d, +1.98 M] | 156 d (112+44 sh) / 4.29 M t [vs N2 -3 d, +2.60 M] | **236** | **7.36 M** |
| cand 2: 1,024 m + per-rock fade | 646 | 146 d (81+65 sh) / 8.34 M t [vs N2 -47 d, +6.60 M] | 149 d (98+51 sh) / 14.16 M t [vs N2 -189 d, +8.84 M] | 180 d (113+67 sh) / 15.40 M t [vs N2 -86 d, +11.63 M] | 175 d (119+56 sh) / 10.64 M t [vs N2 -66 d, +7.79 M] | 147 d (79+68 sh) / 13.17 M t [vs N2 -12 d, +11.48 M] | **180** | **15.40 M** |

### rock set: F3 (27357 rocks)

| candidate | MultiMesh nodes | anvil_pad_N | anvil_pad_SE | ring_mid_E_in | ring_edge_SW_in | anvil_overview_NE | worst view draws | worst view tris |
|---|---|---|---|---|---|---|---|---|
| today (2,048 m, hard 900 m) | 280 | 41 d (41+0 sh) / 0.30 M t [vs N2 -224 d, -1.50 M] | 53 d (52+1 sh) / 0.84 M t [vs N2 -293 d, -2.91 M] | 77 d (59+18 sh) / 4.40 M t [vs N2 -218 d, +1.64 M] | 129 d (77+52 sh) / 9.94 M t [vs N2 -145 d, +7.98 M] | 40 d (40+0 sh) / 0.30 M t [vs N2 -165 d, -1.29 M] | **129** | **9.94 M** |
| N2 control (256 m, cell SELF fade) | 5541 | 265 d (181+84 sh) / 1.79 M t | 346 d (208+138 sh) / 3.75 M t | 295 d (222+73 sh) / 2.76 M t | 274 d (210+64 sh) / 1.96 M t | 205 d (172+33 sh) / 1.60 M t | **346** | **3.75 M** |
| cand 1: 512 m + per-rock fade | 1928 | 242 d (164+78 sh) / 4.11 M t [vs N2 -23 d, +2.31 M] | 243 d (155+88 sh) / 5.60 M t [vs N2 -103 d, +1.85 M] | 246 d (179+67 sh) / 4.94 M t [vs N2 -49 d, +2.18 M] | 228 d (177+51 sh) / 3.71 M t [vs N2 -46 d, +1.75 M] | 218 d (150+68 sh) / 4.35 M t [vs N2 +13 d, +2.76 M] | **246** | **5.60 M** |
| cand 2: 1,024 m + per-rock fade | 700 | 163 d (91+72 sh) / 8.29 M t [vs N2 -102 d, +6.49 M] | 151 d (100+51 sh) / 8.78 M t [vs N2 -195 d, +5.03 M] | 182 d (117+65 sh) / 10.82 M t [vs N2 -113 d, +8.06 M] | 230 d (129+101 sh) / 8.46 M t [vs N2 -44 d, +6.50 M] | 172 d (92+80 sh) / 10.99 M t [vs N2 -33 d, +9.40 M] | **230** | **10.99 M** |

### rock set: ALL (30090 rocks)

| candidate | MultiMesh nodes | anvil_pad_N | anvil_pad_SE | ring_mid_E_in | ring_edge_SW_in | anvil_overview_NE | worst view draws | worst view tris |
|---|---|---|---|---|---|---|---|---|
| today (2,048 m, hard 900 m) | 288 | 44 d (44+0 sh) / 0.33 M t [vs N2 -269 d, -2.48 M] | 55 d (52+3 sh) / 0.87 M t [vs N2 -361 d, -5.66 M] | 78 d (64+14 sh) / 5.22 M t [vs N2 -269 d, +0.43 M] | 149 d (85+64 sh) / 17.38 M t [vs N2 -182 d, +14.00 M] | 42 d (42+0 sh) / 0.33 M t [vs N2 -184 d, -1.98 M] | **149** | **17.38 M** |
| N2 control (256 m, cell SELF fade) | 5744 | 313 d (211+102 sh) / 2.81 M t | 416 d (251+165 sh) / 6.53 M t | 347 d (248+99 sh) / 4.79 M t | 331 d (244+87 sh) / 3.37 M t | 226 d (189+37 sh) / 2.32 M t | **416** | **6.53 M** |
| cand 1: 512 m + per-rock fade | 1957 | 257 d (170+87 sh) / 5.77 M t [vs N2 -56 d, +2.96 M] | 255 d (160+95 sh) / 10.12 M t [vs N2 -161 d, +3.59 M] | 282 d (201+81 sh) / 9.97 M t [vs N2 -65 d, +5.19 M] | 263 d (196+67 sh) / 6.57 M t [vs N2 -68 d, +3.19 M] | 227 d (159+68 sh) / 6.03 M t [vs N2 +1 d, +3.71 M] | **282** | **10.12 M** |
| cand 2: 1,024 m + per-rock fade | 708 | 166 d (94+72 sh) / 12.15 M t [vs N2 -147 d, +9.34 M] | 161 d (105+56 sh) / 17.17 M t [vs N2 -255 d, +10.64 M] | 203 d (127+76 sh) / 21.36 M t [vs N2 -144 d, +16.57 M] | 256 d (138+118 sh) / 15.72 M t [vs N2 -75 d, +12.35 M] | 177 d (94+83 sh) / 18.83 M t [vs N2 -49 d, +16.51 M] | **256** | **21.36 M** |

### (a) per-pocket shape palette, ALL set (worst of the 5 views, visible + shadow)

| candidate | 9 kinds (as built): nodes / draws / tris | palette K=5: nodes / draws / tris | palette K=4: nodes / draws / tris |
|---|---|---|---|
| today | 288 / **149** / 17.38 M | 265 / **114** / 16.71 M | 265 / **114** / 16.20 M |
| N2 | 5744 / **416** / 6.53 M | 5305 / **313** / 6.63 M | 5183 / **272** / 6.38 M |
| cand 1 (512 m) | 1957 / **282** / 10.12 M | 1781 / **195** / 9.96 M | 1759 / **186** / 9.59 M |
| cand 2 (1,024 m) | 708 / **256** / 21.36 M | 645 / **180** / 20.30 M | 644 / **171** / 19.76 M |

### (b) far low-tri shape for big pieces (cliff/outcrop kinds, longest side 8 m or more) past 600 m, ALL set

Measured: big instances past 600 m in view and their LOD0 triangles. Estimated: a 300-tri far shape (one shared mesh, no shadow) in place of those, one extra MultiMesh per cell and kind that has far big rocks.

| candidate | view | big far instances | their LOD0 tris (measured) | with far shape (est.) | saved | extra draws (upper bound) |
|---|---|---|---|---|---|---|
| today | anvil_pad_N | 149 | 0.33 M | 0.04 M | 0.29 M | +44 |
| today | anvil_pad_SE | 382 | 0.79 M | 0.11 M | 0.67 M | +52 |
| today | ring_mid_E_in | 521 | 1.24 M | 0.16 M | 1.08 M | +65 |
| today | ring_edge_SW_in | 1271 | 2.73 M | 0.38 M | 2.35 M | +79 |
| today | anvil_overview_NE | 149 | 0.33 M | 0.04 M | 0.29 M | +42 |
| N2 | anvil_pad_N | 426 | 0.93 M | 0.13 M | 0.80 M | +108 |
| N2 | anvil_pad_SE | 1151 | 2.43 M | 0.35 M | 2.09 M | +131 |
| N2 | ring_mid_E_in | 644 | 1.40 M | 0.19 M | 1.21 M | +137 |
| N2 | ring_edge_SW_in | 723 | 1.54 M | 0.22 M | 1.32 M | +133 |
| N2 | anvil_overview_NE | 447 | 1.02 M | 0.13 M | 0.88 M | +96 |
| cand 1 (512 m) | anvil_pad_N | 965 | 2.11 M | 0.29 M | 1.82 M | +122 |
| cand 1 (512 m) | anvil_pad_SE | 1758 | 3.71 M | 0.53 M | 3.18 M | +126 |
| cand 1 (512 m) | ring_mid_E_in | 2020 | 4.42 M | 0.61 M | 3.81 M | +160 |
| cand 1 (512 m) | ring_edge_SW_in | 1990 | 4.25 M | 0.60 M | 3.66 M | +161 |
| cand 1 (512 m) | anvil_overview_NE | 1188 | 2.66 M | 0.36 M | 2.31 M | +126 |
| cand 2 (1,024 m) | anvil_pad_N | 1178 | 2.59 M | 0.35 M | 2.24 M | +80 |
| cand 2 (1,024 m) | anvil_pad_SE | 2305 | 4.92 M | 0.69 M | 4.23 M | +88 |
| cand 2 (1,024 m) | ring_mid_E_in | 2985 | 6.42 M | 0.90 M | 5.53 M | +109 |
| cand 2 (1,024 m) | ring_edge_SW_in | 3027 | 6.48 M | 0.91 M | 5.57 M | +115 |
| cand 2 (1,024 m) | anvil_overview_NE | 1783 | 3.93 M | 0.53 M | 3.39 M | +79 |

### pop proxy (ALL set)

- today: 288 MultiMesh nodes for 30090 rocks = 104.5 rocks per node on average
- N2: 5744 MultiMesh nodes for 30090 rocks = 5.2 rocks per node on average
- cand 1 (512 m): 1957 MultiMesh nodes for 30090 rocks = 15.4 rocks per node on average
- cand 2 (1,024 m): 708 MultiMesh nodes for 30090 rocks = 42.5 rocks per node on average
