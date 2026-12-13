# CRV17C L1: Costa player notes sheet for the 6 pm hand check (cloud, 13 Dec 2026, delivered 18:22Z)

Deliverable: COSTA_PLAYER_NOTES_v3.md (one page, plain words, no file names). Build it describes: 8d973774 + main 895bbfae + I5 v3.
Sources: CRV17C/I1 CUT_NOTES, item READMEs (CRV17, CRV17B, CRV17C), the data/v70 flags in the v3 tree (checked in code), and CRV17C/K8 NOTES_STATUS.

Calls made while writing (please check before it goes to Costa):
1. **dbstall50 is written as ON.** v3 data has dbstall50_v70 true, Claude1's REFILL 6 note says "v3 keeps dbstall50 ON", and B5 KEEPCLIMB says do NOT apply the OFF stopgap. The L1 brief and K8 say "OFF by design", which looks older. If it is really OFF in the cut, swap item 2 for "Drawbridge stall unchanged (about 64 m/s)".
2. **poolwarm is written as "no change".** v3 data has the flag true, but no code is behind it (CRV17B 10 / I10 ship it OFF pending laptop counts).
3. **Wrecks (n29) are listed as not fixed in this build.** wreckdig_v70 is not in v3 (K8).
4. Numbers come from the gauges: the Bull 70 -> 50 -> 30 -> 10 -> down on shell 4 (B6 / K8 n27); the Drawbridge 428 m and 17.9 s recovery (B5 KEEPCLIMB). The loading-screen numbers are the loadgate values (20 s / 600 s).
