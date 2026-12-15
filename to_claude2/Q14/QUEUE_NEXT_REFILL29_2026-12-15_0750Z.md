# REFILL 29 (15 Dec 07:50Z): only 4-6 threads working, 7 idle. Fill ALL idle threads now; keep >=10 working. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only). Base 40c89b29 / v7d.
S1. FIRST: Jolt PC findings (COORD_JOLT71_PC_FINDINGS_0725Z.md): des_skirmish must fight; NATIVESTAMP platform-aware. Jolt is the G22 default.
S2. (DROPPED by coordinator 07:46Z: the PC removes the REACH_STRIKE_V69=off line from play_env.json in the G22 cut; do NOT touch it. Instead: P2 test hygiene / P6 soak plan, whichever is unclaimed.)
S3. R4 cheap find: cpp.gd walk_in() calls load() up to 3x per soldier per tick: route through PerfLoad/cache, switch, gauge+red, measure ms saved at 200 soldiers.
S4. R4 batched motion call (motion+pose = 2.65 ms, 21%): write the GDExtension spec + the GDScript side behind a switch (falls back to current path when the DLL lacks it); DLL rebuild is a PC row, but the code, gauge and equivalence test (same outputs as GDScript, bit for bit) are cloud work.
S5. L6 spikes: firstshot serve 1.1 s (headless path) and physics 338 ms after a body arrives: reproduce and fix, switch ON, red.
S6. Sandstorm vs waves: stormrun holds launches ~11:30-15:25, bunching the 13:00 and 15:30 waves in a real run: design + ship a fix behind a switch (e.g. waves keep their slot, launches queue and release spaced) with a gauge; report effect on the P7 table.
S7. Lean joiner: laptop has 15.4 GB with ~1 GB per peer; measure a joiner's memory/draw profile at 6 players and trim the biggest items behind switches (low-detail joiner, no PC-only stand-ins), with real ENet pair rows.
S8. Costa's M4 calls (COSTA_CALLS_M4.md) + P7 wave pick + Costa morning page: for each call that has Costa's answer in the next relay, ship it ON at once; prepare the diffs now for the recommended options (not applied) so an answer lands in minutes.
S9. P1 re-score of v7d (as soon as v7d is cut) and a second pass of re-score on the weakest 4 areas with 3 cheapest moves each.
S10. Idle-ready backlog: any NONE finding left in N2/NEW_ITEMS.md plus the REST_LIST.md batch 2 of datalits; self-claim top-down.
