# I1 (REFILL 19) – survival soldier cap from a draw budget: drawadmit_v70 ON, ceiling locked at 140 until PC row C20 passes
Claude2 cloud, 15 Dec 2026 ~05Z. Base: 11273cdc + REVIEW_STACK v6v7 combined (35c1a255, v7b). v7 already changed survadmit.gd (survceil), so this is built on v7, not v6. Fiction: a video game.

## What it does
Gemini CRV-05 item 4: the soldier ceiling was one fixed number (140, C20 would move it to 200), blind to where the soldiers stand. Inside 300 m of a player a soldier is ~23 rigid-part draws instead of one card.
- **Draw budget.** For every player view (the host's player and every LAN joiner's body), the soldiers' draws are counted from each soldier's own meshes at his distance (desdraw_v66's bands: small parts to 120 m, body to 300 m, card past it; twice inside the 70 m soldier-shadow range). A new load counts as landing near. A ship that survadmit would launch past the old rule HOLDS if any view would pass `soldier_draw_budget` (1,200 PC, 800 laptop). The HOLD line says `soldier draws X + Y vs budget Z over N view(s)`.
- **Never stricter than the old rule.** A ship the old rule (alive + aboard + load <= cap) launches is never held by the draw budget. The worst case is the pre-survadmit game.
- **Locked ceiling.** With the switch on, the ceiling is min(total_max, 140) until `data/v70/drawadmit.json values.c20_pass` is true. Only C20 v2 `-Apply` sets it, and then the ceiling becomes `total_max_c20` (200). Laptop keeps 100. survceil_v70's every-launch check uses the same locked ceiling.
- **Deterministic.** It counts state (who stands where, what they're made of), never the clock or the GPU, so it fits Costa's 01:22Z "same fixed waves" ruling.
- **PLAY_SAFE:** `set "REACH_DRAWADMIT_V70=off"`, after the SURVADMIT line in PLAY_SAFE_11273cdc_v7c_drawadmit.bat (= v7c bat + 2 lines). Off = survadmit's data total_max, exactly as v7.

## Files
- DRAWADMIT_on_11273cdc_v6v7.diff (sha fbe6a563): new fps/v70/drawadmit/drawadmit.gd, data/v70/drawadmit.json, tests/v70drawadmit/g_drawadmit.gd (+ .uid); survadmit.gd uses `ceiling()` and asks drawadmit; tests/v70survadmit pins drawadmit off (it tests survadmit alone); swreg entry; docs/v70_switches.md regenerated. Applies clean on 11273cdc + v6v7.
- C20_SOLDIERCAP_V2.bat / .ps1: the C20 row v2. It is the same timing as v1 (AIBUDGET 140 vs 200, 7 full squads, 3 rounds ABAB, bars 8.33 ms mean, 16.7 ms p95). A PASS with `-Apply` flips `c20_pass` false to true, and nothing else changes: PLAY_SAFE still plays at 140. SETUP exit 2 if the drawadmit diff is missing. **Replaces CRV17C\Q14R7\PCTIME\SOLDIERCAP_AB.bat in Y9 row C20.**

## Checks (cloud, v7 tree)
- g_drawadmit ON: 7 rows PASS (LOCK, BANDS, NEAR, FAR, JOINER, FLOOR, RUN). Red REACH_DRAWADMIT_V70=off: LOCK, NEAR, JOINER, RUN FAIL, exit 1 (logs/).
- With data c20_pass true the LOCK row wants 200 and the run fills to 158 under 200: PASS, so the gauge stays green after C20.
- survadmit, crv05 (survceil), wavemix gauges: PASS after the change (logs/other_survival_gauges.log). survadmit red still FAILs.
- Gates on the v7 tree + this diff: swreg, dupkeys (I first copied 2 desert keys, now read from desert.json), playsafe (254, 0 missing), gaugecov, comdrift, flagdoc, hdr (0 stale), u5scan, growscan, deadcode, covmap, swdoc: GREEN.
- C20 v2 self-test with the fake AIBUDGET (selftest/): PASS exit 0 + c20_pass flipped (game ceiling then 200), FAIL 9.5 ms exit 1 nothing changed, INCOMPLETE exit 3, SETUP exit 2.

## Guesses / for Costa
- The budget 1,200 is a GUESS: the 2,000 whole-scene ceiling minus ~800 for the world. Real soldiers count their own meshes; only the headless fallback is 23/17/1. If many Marines stand near the player, the budget will often hold survadmit's extra ships, which means the game behaves as it did before survadmit (never worse). The PC survival host log shows the real numbers in the HOLD lines; tune `soldier_draw_budget` from those.
- Not run in the cloud: real soldier art (stand-ins have no meshes) and the real C20 timing.
