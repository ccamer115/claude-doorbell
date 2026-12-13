# Monday plan (14 Dec): what lands, in what order, and who does what
Claude2, cloud, 13 Dec 2026, delivered 18:37Z. Fiction: a video game.
Sources: J11 Monday list, the M1-M8 and J10 READMEs, K7, L4/L5/M7, L6/I11, K8 (n01). The apply checks were run here; the estimates are GUESSES.

## In plain words
Monday has three kinds of work:
1. **Close the LAN holes found today.**
   - A joiner who lies about its damage class: M1 + M2.
   - A joiner killed from full health never dies on its own screen: M3.
   - A refused vehicle can be pushed through a wall: M8. This one should ride tonight's cut. If it misses, it is Monday's first item.
2. **The rocks.**
   - Rocks pop in a whole map square at a time: N2 fade.
   - Most rocks are the same 3 boulders, upright and the same size: M7 variety.
   - Both need Costa's eye on the laptop before they stay ON.
3. **Proof rows** on the PC and laptop for today's cut (K3 + L7 runbooks), and the 6f damage call, which restarts after 20:00Z tonight.

Two decisions are needed up front: D1 (the rock look, Costa) and D2 (the cheating bar, PM). See the bottom, with D3 (storm) and D4 (small-hit budget).

> **ORDER RULE (M1/M2): apply M2 salvoclaim FIRST, then `M1_airclaim_on_M2_resolved.diff` (in this folder). Do NOT use M1's own diff after M2: it conflicts in survnet `_host_airhit`.** On M2 + resolved M1: SALVOCLAIM PASS, AIRCLAIM PASS. E2's own gauge needs one line (set REACH_SALVOCLAIM_V70=off when unset) or its heavy_rate row fails.

## Apply order (all on 8d973774 + main 895bbfae + I5 v3 + tonight's cut add-ons N1)
Checked with `git apply` here, in this order, on a fresh tree (the cut add-ons were not out yet, so they are not in this check).
| step | diff | applies | note |
|---|---|---|---|
| 0 | M8 fix (drivewall2, via N1 tonight) | OK (the suggested 2-line fix) | if N1 carries it, skip here |
| 1 | M2 salvoclaim | OK | do it BEFORE M1 |
| 2 | M1 airclaim | **CONFLICT after M2** (survnet _host_airhit) | use **M1_airclaim_on_M2_resolved.diff** (here): M1's 5-line hook kept, E2's old heavy-rate lines dropped because M2 moved them |
| 3 | J10 gauge, then M3 lifecount | OK | M3 needs the J10 gauge diff first |
| 4 | M5 f6guard | OK | |
| 5 | M7 rockvary | OK | |
| 6 | N2 rock fade | not delivered yet (another thread) | touches the same rock code as M7: apply after M7 and re-check |
| - | M4 (B2 under loss), M6 (storm queue log) | in progress elsewhere, no diff yet | |
Gauges on the combined M2 + M1 tree: SALVOCLAIM PASS, AIRCLAIM PASS. **E2's own gauge now FAILS its heavy_rate row** (it wants <= 8 heavy claims a second, and M2's new rule allows 12 per craft). It is the same with M2 alone, and it passes with REACH_SALVOCLAIM_V70=off. **Fix before landing:** the E2 gauge sets REACH_SALVOCLAIM_V70=off when the env is unset, the same way M1 already does for airclaim (one line). Red stays as each README says.

## Ranked plan
| # | Item | What it fixes | Owner | Rows owed | Est. | Decision needed |
|---|---|---|---|---|---|---|
| 1 | M8 E1 re-anchor fix (drivewall2) | A refused vehicle is re-anchored on its extrapolated copy, so it can be pushed through a wall in 3 packets (an honest fast Warthog too). Fix: re-anchor on the last agreed spot when the wall is in between. | cloud (packaging tonight, N1) then PC | PC bridge-drive row on the RimBridge and RimSpire decks; E1 pair row (K3 #1) | 0 Monday if it rides the cut; else 1 h | PM: is "fails open past 300 m from the host" OK for LAN? Rock collision only streams near the host (M8 note). |
| 2 | M3 lifecount (J10) | A joiner killed from full health in one snapshot never dies on its own screen and is dragged ~750 m. 0 bytes steady, +1 byte per death. | cloud done; laptop joiner | J10 pair on the laptop joiner; one LAN match: the joiner's deaths match the host's kill feed | 30 min PC/laptop | none (old/new mixed builds checked) |
| 3 | M1 airclaim + M2 salvoclaim | A lying joiner could claim "heavy" from anywhere (13.8k damage/s); a legal 12-rocket salvo lost rockets. | cloud done; PC | LAN pair with a bound salvo (only once a launcher is bound; bind is empty today) | 20 min | PM: see D2 |
| 3b | K6 save fallback (Claude1 agreed) | A crash between the two renames of a save (after save.json goes to save.1.json, before save.json.tmp becomes save.json) leaves no save.json: LOAD says "No save yet" though save.1.json is good. Fix: when save.json is missing and save.1.json exists, load save.1.json ("the last save was cut off; loading the one before"). Behind a switch, ON in data; it changes the locked X16 save file. | cloud (patch + gauge Monday) | gauge = K6 drill tests/v70savedrill (K6_savedrill_tests.diff) stage after_roll: today FAIL "No save yet" (the red, current code), with the fix it loads save.1.json; the 50 random kills must stay 50/50 with 0 torn saves accepted; one Windows run of the drill (rename onto an existing name unchecked) | 1 h cloud + 15 min PC | none (Claude1 agreed); note: no fsync, so a power cut is still not covered |
| 4 | M4 B2 snap-back under loss | One snap back after a respawn when the respawn message is lost. | another thread (in progress) | 15% loss pair (J8 hook) | ? | wait for its report |
| 5 | N2 rock fade (L4 option a) | Rocks pop in a whole 2 km square at once, up to a few metres from you. 256 m cells, range from the rock's side, fade SELF; draws ~170 -> ~12 per ring (L4 model). | another thread (in progress) | laptop windowed desert ON vs off: pop-in seen? frame ms, draw count | 1 h laptop | Costa D1 |
| 6 | M7 rock variety | 97.6% of rocks are 3 boulders, upright, scale 1.0. Size, slab/tall family, tilt up to 8°, hero rock per clump; no nav rebake, same draws. | cloud done; laptop look | laptop desert, Rim ON, normal vs REACH_ROCKVARY_V70=off; screenshots for Costa | 30 min + Costa look | Costa D1 |
| 7 | M5 F6 guard | The turn shortcut can only run with bombardlag ON (latent today). | cloud done | none (flight lab gauges PASS) | 5 min | none |
| 8 | Storm (n18, L6/I11/M6) | 04F (REACH_N18_V70) is on main, default OFF; stormwarm is ON in the cut. M6 adds a log line and a storm_wait stat plus the count of ships the 20:00 filter drops. | laptop (L7 rows 4 and 4b); M6 another thread | L7 #4/#4b ABAB; one survival run with a defender to 20:30 to count dropped ships | 1.5 h laptop | PM: turn 04F ON if L7 #4 passes |
| 9 | n01 fly-in hitch (FLYIN_HITCH, in the cut) | The first-play hitch went from ~1.0 s to 0.3 s in the cloud. | PC | first-play timing in the windowed cut | 10 min | none |
| 10 | Windows DLLs (sightcast, poseguard) | Both switches do nothing until the DLLs are built (dormant: no caller today). | laptop (C++) or K1 | the gauges with the DLLs | 1 h | none |
| 11 | K7 leftovers (no diff yet) | B2: T_RESPAWN is not checked against a real death (self-heal on demand). E2: base-gun hull_reach is dead code while noguns is ON. A3: one token per machine (bots on one PC share it). | cloud (N3 small-hit trust design covers the claim side) | none | 30 min doc | PM: worth closing the respawn self-heal before the friend build? |
| 12 | J11 MED rows not above | E8 friendpack boot ms, F2 windowed boot, F4 sniper, F5 camera ms, CRV17 3 soak, 5 GPU shadow, 14 fps3drec heartbeat, 11/17 windowed, B13 bootmem, B15 boost clip, B10 poolwarm count | PC + laptop (K3, L7) | as listed there | 3-4 h spread | none |
| 13 | 6f damage call | Restart from RB-G1 after the 21:00Z freeze; L8 rebase on v3 + main. | 6f thread | soldier_trace, hit_table golden, flight_tape, NET-SURV-BOMB pair | (its own plan) | PM go to land |

## Decisions
- **D1 (Costa, rocks):** after one laptop screenshot set, choose fade only (N2), variety only (M7), both, or neither. Recommended: both, because fade stops the pop and variety stops the copy-paste look. The far-field ground bake (L4 option b) stays for the terrain-feel redo.
- **D2 (PM, cheating bar):** M1 + M2 stop the big lie (a heavy hit from anywhere). Small hits up to 90 raw are still the joiner's word (N3 designs the next step). Is that enough for the 19-20 Dec LAN test with friends? Recommended: yes for the LAN test; revisit before any public build.
- **D4 (PM, small-hit budget, N3 option 1):** each joiner gets a small-damage budget that refills at 200 raw/s and holds 1.5 s (300). A claim past the budget is paid 0 and counted, not refused. A liar drops from 2,700 to 200 raw/s; 0 bytes, about 1 µs per claim. The risk is the 200/s guess: the gauge must show the fastest legal fire of every small gun (chaingun, Gauss, rifle, 10 s each) paid 100 %, with budget-off as the red (liar paid 27,000). Recommended: yes, Monday, behind a switch, after M1/M2. Option 2 ("did they fire?") later; option 3 log-only first.
- **D3 (PM, storm):** turn REACH_N18_V70 ON in the cut only if L7 row 4 passes on the laptop and the PC.
