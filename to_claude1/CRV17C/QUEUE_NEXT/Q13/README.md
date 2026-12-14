# Q13 AIR-01 Part 2 prototypes: aidiff, aipulse, aitells on PC main 3b73c817 (Claude2 cloud, 14 Dec ~14:40Z). Nothing pushed. Fiction: a video game.

## Result: DONE (cloud). 3 switches, each ON in data with a PLAY_SAFE off line and a gauge whose red fails. Frame rows: cloud micro row only; AIBUDGET 100/200 = PC owed (FRAME_COST_ROWS.md).
Apply in order on 3b73c817 (each `git apply --check` OK on a fresh tree): 01 aidiff -> 02 aipulse -> 03 aitells -> 04 micro bench (tests only).

| # | switch | plan item | what it does | gauge ON | red (=off) |
|---|---|---|---|---|---|
| 01 | aidiff_v70 | 3 (C5, C6, C7) | Amalgam profile per level (Standard/Hard/Legend; level = env REACH_AI_DIFFICULTY, else survival's pick): reaction x, aim cone x, burst/gap x, Hard+ keep firing at the last-seen spot for 1-1.5 s after sight breaks, shorter grenade token, veteran promotion 25 % Hard / 60 % Legend (veteran numbers, no art; a fixed roll from the soldier id, so no random stream is reshuffled). Species rhythm on every level: Grunts short bursts + short gaps, Elites long + long, same trigger share (same dps). Marines never change. | PASS 5/5: Grunt burst 0.54x Elite's, share differs 2 %; Elite trigger ticks/min 1,462 < 1,792 < 2,086; suppress 15 ticks then stops by 2.55 s; veterans 0 / 279 of 1,000; Marine neutral | FAIL 4 (all equal, no suppress, 0 veterans) |
| 02 | aipulse_v70 | 4 (C4) | Host, 1 Hz: pressure from host health lost, deaths, Command damage and Amalgam within 15 m of any player; decays 0.92/s. Peak (>= 1.0): 30 s lull (no new table entry, no launch), at most once per 60 s. Calm (< 0.1 for 20 s): the next entry up to 20 s early. Cap check unchanged. NOT built: landing side away from where the group was hit (needs an LZ choice; post-freeze). | PASS 3/3 on the real surv._due: winning -20 s each; struggling ships 1 and 3 +23 s, others on time; near-only pressure makes a lull | FAIL 3, every release on its table time |
| 03 | aitells_v70 | 6 | Callouts after decisions through the existing bark arbiter: "grenade" (aigren wind-up), "flank" (order_flank), "fallback" (state FALLBACK); grenade/flank are key barks (inside the 1.5 s squad cooldown). Leader death: surviving Elites berserk 1.5 s (reaction cleared, gaps x0.5). | PASS 5/5: grenade bark at the wind-up, flank at 10.2 s inside cooldown, fallback at once, berserk 58 vs 43 trigger ticks | FAIL 4 |

Regression: J-23 gauges on the final tree with their data flags set true in a scratch copy: aifiremove PASS (77/77/0/77, same as J-23), aigren PASS (5/5). aigren's grenade spawn error ("instantiate on null") is the known cloud missing-import noise.

## Findings for J-33 (laptop: "aifiremove on and off gave identical fights on the PC")
1. **On main 3b73c817 both J-23 switches ship OFF in data**: data/v70/aifiremove.json `"aifiremove_v70": false` and aigren.json `"aigren_v70": false` (the comments still say "Default ON"). Any arm that relied on data, not env, ran OFF.
2. **The J-23 gauges unset their env** (OS.unset_environment) and then read data, so on 3b73c817 their green arm reads OFF and FAILS (logs/final_aigren.txt; aifiremove the same). A green arm run on the PC would have looked like "no change".
3. aifiremove reads its switch once (static cache), so an env set after the first call is ignored.
Check the PC arm's env lines and the data flag first. I did not change either flag (PC's call).

## Notes
- Barks have no voice audio in the game today: a tell is the speaker's gesture + the 'bark' event (+ telemetry). No sound added or generated (Rule 10). A voice pack would be a library-sourced job later.
- Survival difficulty today is Standard/Hard only; "legend" exists in aidiff for REACH_AI_DIFFICULTY=legend.
- Standard changes only the species rhythm (same trigger share). Everything else needs Hard or Legend.
- All values are GUESSES until the eyes-on rows and Costa's feel call.

## PC rows owed
FRAME_COST_ROWS.md rows 1-3; eyes-on: a Hard survival 10 min ON vs OFF (Elites suppress after you duck, Grunts chatter, a lull after a bad moment, a berserk Elite after his leader dies); golden soldier_trace re-record expected to change with aidiff ON (rhythm) and match with all three =off.
