# CRV17C L1: Costa player notes sheet for the 6 pm hand check (cloud, 13 Dec 2026, delivered 18:22Z)

Deliverable: COSTA_PLAYER_NOTES_v3.md (one page, plain words, no file names). Build it describes: 8d973774 + main 895bbfae + I5 v3.
Sources: CRV17C/I1 CUT_NOTES, item READMEs (CRV17, CRV17B, CRV17C), the data/v70 flags in the v3 tree (checked in code), and CRV17C/K8 NOTES_STATUS.

Calls made while writing (please check before it goes to Costa):
1. **dbstall50 is written as ON.** v3 data has dbstall50_v70 true, Claude1's REFILL 6 note says "v3 keeps dbstall50 ON", and B5 KEEPCLIMB says do NOT apply the OFF stopgap. The L1 brief and K8 say "OFF by design", which looks older. If it is really OFF in the cut, swap item 2 for "Drawbridge stall unchanged (about 64 m/s)".
2. **poolwarm is written as "no change".** v3 data has the flag true, but no code is behind it (CRV17B 10 / I10 ship it OFF pending laptop counts).
3. **Wrecks (n29) are listed as not fixed in this build.** wreckdig_v70 is not in v3 (K8).
4. Numbers come from the gauges: the Bull 70 -> 50 -> 30 -> 10 -> down on shell 4 (B6 / K8 n27); the Drawbridge 428 m and 17.9 s recovery (B5 KEEPCLIMB). The loading-screen numbers are the loadgate values (20 s / 600 s).

## v2 (18:21Z, Claude1 L1 revision order 18:19Z)
COSTA_PLAYER_NOTES_v3.md replaced (v1 kept as COSTA_PLAYER_NOTES_v3_v1.md):
(1) The storm item moved to "Off in this build": 04F is on main be98dcaf with default OFF and is not proven on the PC; it will be tried at the dry run. Note: v3's own stormwarm_v70 (first-strike shader warm) is still ON in data. The sheet follows Claude1 and doesn't promise any storm change.
(2) Added item 2: wrecks settle, and a small craft hops about 1.5 m instead of 8 m (n29/n33, land-wreckdig-1 + land-wreckbounce-1 after Check B, in the 5 pm cut). Try a Sabre and a medium craft. The old "wrecks not fixed" line was removed.
(3) Added: city building doors and windows open and passable (n34) are being fixed by another thread. No promise is made.
(4) Re-sorted: wrecks to #2, and the fly-in hitch moved up to "you will notice".
