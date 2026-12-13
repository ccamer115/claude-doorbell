# Costa's notes n01-n34: what the 5 pm cut does about each one (R3, Claude2 cloud, 13 Dec ~19:15Z). Fiction: a video game.

Built from K8 NOTES_STATUS.md (tracker copy 18:20Z + Claude1's 18:20Z updates) and the CRV17C folders delivered since (N01, M3, M4, K9/B7, N1). "Cut" = 8d973774 + main 895bbfae + I5 v3 + N1 add-ons, plus land-wreckdig-1 + B7 on main (Claude1 18:20Z). Switch names are data/v70 (or older) flags; "red" = env off.

## In plain words
- **Fixed and ON in the cut: 26 notes.** Most need only your hand check tonight.
- **Fixed but OFF by default: 1** (n18 04F storm stutter, PC lane).
- **Diagnosed only: 2** (n01 spawn place, n02 the 40 s). They wait on one PC log line.
- **Monday: 1 more fix on top of a cut fix** (n20 snap-back under packet loss, plus the one-hit kill).
- **Another lane owns it: 5** (n26 buy menu, n28 low flight, n30 gunner seat, n31 graphics setting, n34 city doors).
- **⚑ No fix path yet: n01** (the start place depends on what you want; see N01). Every other note has a fix in the cut or in a named lane.

## Table
Status key: **ON** = fixed, switch ON in the cut · **OFF** = fixed, default OFF · **DIAG** = diagnosed only · **MON** = Monday diff · **LANE** = another thread or the PC owns it.

| Note | Your note (short) | Status | Switch | Proven where | What you should see |
|---|---|---|---|---|---|
| n01 ⚑ | Drop-in spawns far away, not high up | DIAG | flyin_v69 (+ flyhitch, ON) | cloud: the fly-in starts 8.1 km out at 7,000 m (CRV17C/N01). PC owed: the first "FLYIN start"/"DROPIN start" log line + which bat | With PLAY.bat: you start very high, far out. With PLAY_SAFE.bat the fly-in is OFF and the old cutscene plays (1.7 km out, 180 m up) |
| n02 | Reached base in 5-7 s, not ~40 s | DIAG | flyin_v69 | cloud: 37.5 s hands-off, 33.9 s flat out from the v1.2 start (N01) | ~35-40 s from the fly-in start. If you get 5-7 s, the fly-in did not run (see n01) |
| n03 | Drawbridge won't fly slower than 90 m/s | ON | stallflight_v69 (main) | cloud B5; PC hand check owed | Slow flight works down to the stall (see n32) |
| n04 | No stall when climbing | ON | stallflight_v69 | tracker fixed G16_0935, you confirmed | Climbing bleeds speed and stalls |
| n05 | Nose down: no speed gain | ON | stallflight_v69 | tracker fixed, you confirmed | Diving gains speed |
| n06 | Flight to hover: altitude locks, momentum lost | ON | Z-only hover (main) | tracker fixed, you confirmed | Z switches to hover and keeps momentum |
| n07 | Drawbridge exit teleports to the back | ON | bayexit_v69 | tracker fixed, you confirmed | You get out inside the bay |
| n08 | Survival clock starts only when leaving the vehicle | ON | holding_clock (N18 diff 02, main) | cloud ri_flyin start row; PC confirm owed | The clock runs from the moment you spawn in |
| n09 | Trebuchet: hold Space, dies within a second | ON | hovertrim_v68 + tiltsafe_v68 | cloud desert hover PASS, 0 upsets; red FAIL (CRV17C C1). PC hand check with art owed | Holding Space lifts it; no tip-over death |
| n10 | Small MAD flyers: Space tap, camera pans, blows up | ON | same as n09 | cloud: Moth, Crossbow, Ballista PASS, 0 upsets | Same: a tap lifts, no blow-up |
| n11 | Crossbow tops out ~30 m/s | ON | boost rows (main) + boostfx_v70 | cloud CRV17B/15; PC hand check | Crossbow reaches real flight speed |
| n12 | Delete the big gray survival turrets | ON | (main) | tracker fixed | Gone |
| n13 | Firebase turrets need different real weapons | ON | (main) | tracker fixed | Each turret type fires its own weapon |
| n14 | LAN: joiner vanishes entering a vehicle | ON | vehnet (N18 diff 03, main) | code in main; real LAN pair owed | The joiner stays visible in the seat |
| n15 | LAN: joiners refused seats / pad vehicles | ON | N18 diff 03 + seatrace_v70 | cloud E4 gauge; LAN pair owed | Joiners can take seats and pad vehicles |
| n16 | LAN: host name tag missing on the joiner | ON | N18 diff 03 (main) | code in main; LAN pair owed | The host's tag shows over the host |
| n17 | LAN: Firebase auto turrets on the joiner | ON | aatgt_v70 | cloud in-process PASS; pair needs Anvil art (laptop/PC) | Turrets fire and show on the joiner |
| n18 | Storm stutter on the laptop | OFF | 04F (main be98dcaf, OFF) + stormwarm_v70 (ON) | stormwarm gauge (CRV17B/12); laptop A/B owed | Less stutter when the storm hits; 04F only if switched on |
| n19 | Hitch when an Amalgam ship explodes | ON | (main) | tracker fixed | No hitch |
| n20 | LAN: joiner snaps back on respawn; hits refused after death | ON (+MON) | respawnsync_v70 (cut); respawnhold_v70 + lifecount_v70 Monday | cloud pair: B2 ON PASS / OFF FAIL; M4 fixes the 15 % loss case, M3 the one-hit kill (Monday) | No snap back to the death spot on a normal LAN. Heavy packet loss is Monday |
| n21 | LAN: joiner ~1 fps near the Warthog | ON | lan_15f (main) | cloud B3: the fix holds, nothing left | Normal frame rate near a Warthog on the joiner |
| n22 | Hold Ctrl 3 s on the ground to shut engines off | ON | engoff_v70 | cloud engoff 7/7, red FAIL | Holding Ctrl 3 s shuts the engines off |
| n23 | Drawbridge/Crossbow forward flight weak | ON | fl_01 oomph | cloud 3/3, red FAIL | Forward flight has real push |
| n24 | Hover belly hit at 25 m/s does no damage | ON | fl_01 hithover | cloud 2/2, red FAIL | A belly hit at speed does damage |
| n25 | Nose-down ground touch backs the craft up | ON | fl_01 hitplane | cloud 2/2, red FAIL | No push back: the nose hits |
| n26 | Buy menu shows old pictures | LANE | (PC buy menu) | PC | Cards stay hidden until the new pictures exist |
| n27 | Bull too weak vs aircraft | ON | shellair_v70 (main 895bbfae) | cloud B6: down on shell 4 | A Trebuchet goes down in about 4 shells |
| n28 | Trebuchet lags when flying low | LANE | lowfly (owner thread) | owner thread | - |
| n29 | Enemy wrecks bounce instead of settling | ON | wreckdig_v70 (land-wreckdig-1 + B7, main) | cloud K9 12/12 PASS, 12/12 reds | Wrecks dig in and settle |
| n30 | Gunner seat (gunship chin guns) | LANE | (owner thread) | owner thread | - |
| n31 | Low / High graphics setting | LANE | (PC runner) | PC timing | - |
| n32 | Drawbridge stall speed 50 m/s | ON | dbstall50_v70 | cloud B5 gauge | The Drawbridge stalls near 50 m/s, not 90 |
| n33 | Small craft bounce too high (~8 m) | ON | wreckdig_v70 small.skid (B7 data) | cloud K9: 8.5 m -> 1.65 m, red 10.5 m; laptop sand run owed | Small crashed craft hop ~1.5 m on hard ground, none on sand |
| n34 | City doors and windows open and passable | LANE | (another thread) | owner thread | - |

## Count check
ON 26 (n03-n17, n19-n25, n27, n29, n32, n33) + OFF 1 (n18) + DIAG 2 (n01, n02) + LANE 5 (n26, n28, n30, n31, n34) = 34. n20 also has a Monday part (M3, M4). Hand checks or LAN/laptop rows are still owed on most ON rows (column 5).
Not from a note but in the cut: A1 remotewatch_v70 (a joiner far from the host keeps its ground) and A6 netlast_v70 (a remote no longer sticks one pose behind).
