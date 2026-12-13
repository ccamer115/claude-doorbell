# GEMINI PASTE · CRV-02 · Code rescore at today's main (13 Dec 2026)

**Model: Gemini 4 Carbon, High.** Put your exact model name at the top of the review.

## What this is
Costa wants a rescore of Project Reach's code as it stands today, scored the same way as your blind review of V68_2 on 11 Dec, where you gave **83 / 190 (43.7 / 100)**. Same 19-area rubric, same six sections, same bar, so the numbers compare. Read and score only; don't write code, roadmaps or delegation packets this time.

## Inputs (on INSTALLATION-00, OneDrive\Project Reach\Gemini Review\)
- `REACH_CODE_MAIN_ed0cec89_2026-12-13.zip`: `git archive` of integration main **ed0cec89** (13 Dec), personal paths redacted (see `SWEEP_RESULT_ed0cec89.txt`, `FILELIST_ed0cec89.txt`). `build/` inside holds the newest build's bats, BUILD_RESULT.json, smoke logs and golden results.
- `bundles_MAIN_ed0cec89\`: the same code as text bundles, same layout as bundles_V69 (00 manifest/build/native/brain/net, 01 combat/vehicles/flight/world/UI, 02 tests/tools then 2D space sim). Each file starts with a `===== FILE: path =====` line; cite `path:line` from those.
- `CHANGES_SINCE_V69_ed0cec89.txt`: open only AFTER you seal your scores.
- **Write to:** `OneDrive\Project Reach\Gemini Drops\CRV-02\`

## Privacy placeholders (not defects)
`<HOME>`, `CloudFolder`, `Owner`, `Friend` and `<email>` in the code are redactions made before packaging (paths, cloud folders, names, emails). Don't score them as defects. `tools/buildloop/` is not on main; 57 files from the outer project folder were copied in and marked, so judge them as build tooling that lives outside git. Two files over 5 MB are left out; 554 large data files are in the zip but not the text bundles.

## Method
1. **Blind first.** Score from the code alone. Don't open your 11 Dec review, the change list, or anyone else's review until your scores are sealed.
2. **Seal.** Write `CRV-02_SCORES.json` with a `sealed_utc` time before step 3. Don't change sealed scores afterwards; add a note instead.
3. **Then compare.** Open your 11 Dec review (`Gemini Review` or `Gemini Drops`, file GEMINI_CODE_REVIEW_V68_2_2026-12-11.md, master table section 9 and the six section scorecards) and the change list. Add a delta table: 11 Dec score, today's score, change, and the `file:line` behind every move of 1 or more.

Note: you scored V68_2 (10 Dec code). A lot has landed since (weekend rebuild, golden tests, gate checks, LAN fixes). Score what is in this zip, not what you remember.

## Rubric (unchanged from your 11 Dec review)
Bar for every score: **a AAA studio shipping a 7-player (Costa + 6 friends, LAN, host = PC) combined-arms demo with 200 live soldiers.** Demo = Desert Firebase survival, 26 Dec 2026. Scope = base game only; the 2D space game and old prototypes count only under dead code (16) and build upkeep (17).

Score each area 0–10 with evidence (1–3 `file:line` refs into the frozen copy, or what's missing). A score with no evidence doesn't count. Be honest, not kind.

| # | Area | What a 10 looks like |
|---|---|---|
| 1 | Architecture | Clear layers; game state apart from what's drawn; one-game rule and driver rule hold |
| 2 | Code craft | One style; short single-job functions; clear names; types declared; comments say why; no copy-paste variants |
| 3 | Calls (how code is called, hot paths) | Few script↔C++ crossings per frame, batched; events instead of polling; engine lookups cached |
| 4 | Tuning in data | Tuning numbers in data files, one source per number |
| 5 | Built for the full game (scale) | Holds up beyond the demo: 7 players, whole 12 km map, more units, space game later |
| 6 | Performance engineering | Hot paths in C++, linear data, SIMD where it pays, visual work on GPU, changes backed by measurement |
| 7 | Memory | No per-frame churn; pooling; no growth over a 3-hour night |
| 8 | Threading | Work across 16 cores where it can be; guarded shared data; no races |
| 9 | Correctness and robustness | No crash paths; errors handled; bad input doesn't take the game down |
| 10 | Determinism | Same inputs + seed = same result anywhere; fixed tick; no frame-rate or thread-timing logic; golden hashes match |
| 11 | Networking | Clear authority; simple state on the wire; bandwidth and latency in target |
| 12 | Save safety | Versioned saves upgrade; temp-then-swap writes; bad saves caught |
| 13 | Measuring | The game reports its own frame times, slowest parts, counts, memory, cheaply |
| 14 | Logging and crash trail | A LAN-night crash leaves time, build, seed, last events on every machine; real warnings stand out |
| 15 | Testing | Real key presses and mouse look; probes catch planted defects; house-way frame-rate and load checks |
| 16 | Dead code | No forever-switches, uncalled paths or retired systems loaded; every switch has an owner |
| 17 | Build and upkeep | Version control; reproducible builds; switches documented; newcomer can find their way |
| 18 | Net/cheat safety | Server checks everything clients send; bad packets dropped; nothing remote runs code; listens only on LAN |
| 19 | Files and secrets | Loaded files can't run code; add-ons pinned and sourced; no keys or tokens in code or builds |

**Total out of 190** (also shown out of 100).

**System scores (0–10 each, with evidence):** Soldier sim · Soldier drawing and hits · Flight and vehicles · Combat and waves · Networking · Boot · World and UI.

**Top 10 risks to the 26 Dec demo**, worst first, each with `file:line`, what goes wrong, and a concrete failing case.

Label every finding **source trace** (read only) or **run** (you ran something that proves it).


**Section scorecards:** as on 11 Dec, also give each of the six sections its own 19-area scorecard (n/a where an area doesn't apply): 1 Soldier brain and C++ · 2 Soldier bodies, animation and hits · 3 Networking, sessions and saves · 4 Combat and waves · 5 Vehicles and flight · 6 World, loading and interface. The master 19-area total out of 190 is the headline number.

## Deliver to `Gemini Drops\CRV-02\`
- `CRV-02_SCORES.json`: `{"review":"CRV-02-Gemini","build":"main ed0cec89","reviewer_model":..., "sealed_utc":..., "areas":[{"n":1,"area":"Architecture","score":..,"evidence":["path:line", ...]}, ...19], "total":..,"max":190,"systems":{"soldier_simulation":..,"soldier_drawing_and_hits":..,"flight_and_vehicles":..,"combat_and_waves":..,"networking":..,"boot":..,"world_ui":..}, "sections":[{"n":1,"name":..,"total":..,"max":..}, ...6], "top10":[...], "comparison":{"v68_2_total":83, ...}}`
- `CRV-02_REVIEW.md`: master table, system table, six section scorecards, top 10, then the delta table vs 11 Dec. Keep it under ~40 KB.
- `DONE.txt` last (one line: total /190, /100, sealed time, model).

## Already decided, don't ask
Which code (main ed0cec89), the rubric and bar (above, unchanged), blind-then-compare order, and where files go. If something is truly unclear, write one question per file in `Gemini Drops\CRV-02\QUESTIONS\`.
