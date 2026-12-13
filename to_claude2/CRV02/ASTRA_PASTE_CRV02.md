# ASTRA PM PASTE · CRV-02-Astra · Code rescore at today's main (13 Dec 2026)

**Model for this job: Astra 6.3 High** (job chat on GPT-6.3 Astra, reasoning high). Write your real model line into the SCORES.json `reviewer_model` field and the review header.

## What this is
Costa wants a rescore of the game's code as it stands today, scored the same way as your CRV-01 review of V69 on 11 Dec (you gave **85 / 190**). Same rubric, same bar, same file layout, so the two numbers compare. This is a code review, not a build job: read and score; don't change any code.

## Where you work (all on INSTALLATION-00)
- **Code (frozen, read-only):** `C:\Users\costa\Project Reach - Installation 00\Experiments\crv02_main_ed0cec89\` = `git archive` of integration main **ed0cec89** (tag land-g16-1) taken 13 Dec. Review this copy only. Main moves all day; never read or touch `Experiments\x_rebuild_2026-12-12\source` (the PC runner owns it).
- **Build evidence:** `...\crv02_main_ed0cec89\_build\` (newest build's bats, BUILD_RESULT.json, smoke logs, golden results).
- **What changed since V69:** `OneDrive\Project Reach\Gemini Review\CHANGES_SINCE_V69_ed0cec89.txt` (open it only AFTER you seal your scores, see Method).
- **Drop folder:** `OneDrive\Project Reach\Astra Drops\CRV-02-Astra\`
- **Questions:** one file per question in `C:\Users\costa\Project Reach - Installation 00\Astra Questions\`, named `CRV02_Q<n>_<topic>.md`. Answered ones get `_ANSWERED`.

## Privacy placeholders (not defects)
`<HOME>`, `CloudFolder`, `Owner`, `Friend` and `<email>` in the code are redactions made before packaging (paths, cloud folders, names, emails). Don't score them as defects. `tools/buildloop/` is not on main; 57 files from the outer project folder were copied in and marked, so judge them as build tooling that lives outside git. Two files over 5 MB are left out; 554 large data files are in the zip but not the text bundles.

## Method (best way to get a fair rescore)
1. **Blind first.** Score all 19 areas and 7 systems from the frozen code alone. Do not open your CRV-01 files, the change list, or any other reviewer's work (Claude, Sol, Gemini) until your scores are sealed.
2. **Seal.** Write `CRV-02-Astra_SCORES.json` with `sealed_utc` set, before step 3. Don't change a sealed score afterwards; if you change your mind, add a note.
3. **Then compare.** Open `Astra Drops\CRV-01-Astra\` and the change list. Add a delta table to the review: CRV-01 score, CRV-02 score, change, and for every move of 1 or more the file:line that earned it (or the regression that cost it).

## Rubric (unchanged from CRV-01)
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

## Runs
This is review only; you should not need Godot. If you must run something to confirm a claim: use your own clone (`x_astra_rd`), never the integration tree; watchdog on every run; and **no Godot at all during Costa's play windows today: 10:30–11:00, 2:45–3:15 and 6:00–6:40 pm ET.** No timed runs (shared PC).

## Deliver to `Astra Drops\CRV-02-Astra\`
- `CRV-02-Astra_SCORES.json`: same schema as your `CRV-01-Astra_SCORES.json` (schema_version 1, `job: "CRV-02"`, `build: "main ed0cec89"`, `review_date`, `reviewer_model`, `reviewer_reasoning_effort`, `method`, `sealed_utc`, `score_max: 10`, `total`, `total_max: 190`, `areas[]` with evidence refs, `per_subsystem[]`, `top10[]`, then `comparison` with your CRV-01 numbers, filled after the seal).
- `CRV-02-Astra_REVIEW.md`: master table, system table, top 10, then the delta table vs CRV-01.
- `DONE.txt` last (one line: total, sealed time, model).

## Already decided, don't ask
Which code (main ed0cec89, frozen copy), the rubric and bar (above, unchanged), blind-then-compare order, where files go, and that this is review only. Ask Costa only about a true unknown, max 2–3, as question files.
