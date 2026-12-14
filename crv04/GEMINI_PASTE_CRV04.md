# GEMINI PASTE · CRV-04 · Code rescore at PC main e7219965 (14 Dec 2026)

**Model: Gemini 4 Carbon, High.** Put your exact model name at the top of the review.

**Helpers (required, to save tokens):** use **Gemini Neon** helper subagents for all simple work: listing files, running the git reads and searches, pulling `path:line` evidence, counting, packaging the drop and checking the JSON. Keep **Carbon** for the judgement only: the scores, the system scores, the top 10 and the delta.

## What this is
Costa wants a fresh rescore of Project Reach's code at today's integration main **e7219965**, scored exactly like your CRV-03 last night (**85 / 190** at da2ae5e8). Same 19-area rubric, same six section scorecards, same bar, so the numbers compare. Read and score only; no code, roadmaps or delegation packets.

## The code: read it in place, at one fixed commit (same no-copy method as CRV-03)
- **Repo (read-only for you):** `C:\Users\costa\Project Reach - Installation 00\Experiments\x_rebuild_2026-12-12\source`
- **Commit to review:** `e7219965` (local only, never pushed; all PC gates green 14 Dec ~20:25Z). Review only this commit.
- **The working folder keeps moving** (the PC runner lands work on it tonight), so never read the files on disk directly. Read them from git at the fixed commit, read-only:
  - list files: `git --no-optional-locks -C "<repo>" ls-tree -r --name-only e7219965 -- fps native data tests tools ci client docs`
  - read a file: `git --no-optional-locks -C "<repo>" show e7219965:fps/path/file.gd` (line numbers = that commit's lines; cite `path:line`)
  - search: `git --no-optional-locks -C "<repo>" grep -n "pattern" e7219965 -- fps native`
- **Never** run anything in that repo that writes: no checkout, switch, reset, stash, commit, fetch, pull, gc, worktree, tag or branch. If you'd rather browse plain files, export a code-only copy into your own folder `C:\Users\costa\Project Reach - Installation 00\Experiments\crv04_gemini\` with `git -C "<repo>" archive e7219965 fps native data tests tools ci client docs project.godot export_presets.cfg README.md STATE.md TUNING.md | tar -x -C <your folder>` (a few MB, code only).

**Read (in scope):** `fps/` (the game), `native/` (C++ GDExtension source), `data/` (tuning JSON; skim big files), `tests/`, `tools/` and `ci/` (build, gate and rule checks), `client/`, `docs/` (v70_architecture.md, v70_switches.md), `project.godot`, `export_presets.cfg`, `README.md`, `STATE.md`, `TUNING.md`.
**Outside git but part of the build:** `C:\Users\costa\Project Reach - Installation 00\tools\buildloop\` (reach_build.py, rule_checks.py). Judge it as build tooling; if it is now in git at e7219965 (CRV-04 job E), judge that copy and say so.
**Build evidence:** the newest folder in `C:\Users\costa\Project Reach - Installation 00\Test Builds\` whose `BUILD_RESULT.json` names e7219965 (tonight's cut). Read `BUILD_RESULT.json`, the `.bat` launchers (PLAY_SAFE.bat = every new switch off) and `_logs\`. If no such folder exists when you start, say so and score build evidence from the commit alone.
**Skip:** `assets/`, `audio/`, `bin/`, `maps/` art, any `.glb .png .jpg .ctex .res .import .pck .exe .dll .bin .wav .ogg`, the `.godot/` cache, `Test Builds` binaries, and the old side folders `_J50_FOLD _vulghost_docs dfx01 wfx01 gunlook_tools *_pkg sim`. The 2D space game and old prototypes count only under dead code (16) and build upkeep (17). Note: much of the space layer was removed today (tag `pre-space-removal-2026-12-14` keeps it).
**Paths in your drop:** write repo-relative `path:line`; leave out personal folder names.

## Background pack (open only AFTER you seal)
All in `C:\Users\costa\Project Reach - Installation 00\Handoff Documents\CRV04_2026-12-14\`:
- `CHANGES_SINCE_CRV03_da2ae5e8_e7219965.txt`: every commit from `da2ae5e8` (your CRV-03 commit) to `e7219965`. Full diff: `git -C "<repo>" diff --stat da2ae5e8 e7219965` and `git -C "<repo>" diff da2ae5e8 e7219965 -- <path>`.
- `GEMINI_REVIEW_PACK_README_v4_e7219965.md`: what changed today, by area, and where the team thinks the risk is. **Section 0 first:** e7219965 contents, and the host memory leak is FIXED (sharecap_v70, verified on the PC).
- `CRV03_FINDINGS_AND_FIXES.md`: each of your CRV-03 findings (and Astra's) with the fix the team says addressed it. These are claims from hand-back notes. **Check each against e7219965 yourself**; a claimed fix that isn't in the commit, or doesn't work, is a finding.
- `INDEX_CRV04_JOBS_2026-12-14.md`: the 7 jobs aimed at specific CRV-03 areas (A net/cheat, B networking, C saves, D dead code, E build, F logging, G measuring/testing).
- Paths inside these files like `CRV17C/...` or `QUEUE_NEXT/...` point at team hand-back folders; you don't need them. The commit is the truth.

## Scores so far (for the delta, after the seal)
| Review | Commit | Astra | Gemini |
|---|---|---|---|
| CRV-01 / 11 Dec | V69 / V68_2 | 85 | 83 |
| CRV-02 / 13 Dec | main ed0cec89 | 96 | 85 |
| CRV-03 / 13 Dec | main da2ae5e8 (G19) | 100 | **85** |
Your CRV-03 #1 risk was the 6-seat cap (host + 5); #2 joiner craft guns doing no networked damage to infantry. Score this commit on its own merits; old numbers are only for the delta table.

## Method (blind, then compare)
1. **Blind first.** Score all 19 areas and 7 systems from commit e7219965 alone. Don't open your CRV-03 files, the background pack, or any other reviewer's work until your scores are sealed.
2. **Seal.** Write the SCORES.json with `sealed_utc` set before step 3. Never change a sealed score; add a note instead.
3. **Then compare.** Open your CRV-03 drop (`C:\Users\costa\OneDrive\Project Reach\Gemini Drops\CRV-03\`) and the background pack. Add a delta table: CRV-03 score, CRV-04 score, change, and for every move of 1 or more the `path:line` that earned it (or the regression that cost it). Add a **findings check**: for each CRV-03 top-10 item, FIXED / PARTLY / OPEN at e7219965 with `path:line`.

## Rubric (unchanged from CRV-01, CRV-02 and CRV-03)
Full text: `Handoff Documents\CRV04_2026-12-14\RUBRIC_CRV04.md` (identical to RUBRIC_CRV03.md).
Bar for every score: **a AAA studio shipping a 7-player (Costa + 6 friends, LAN, host = PC) combined-arms demo with 200 live soldiers.** Demo = Desert Firebase survival, 26 Dec 2026. Scope = base game only.

Score each area 0–10 with evidence (1–3 `file:line` refs at e7219965, or what's missing). A score with no evidence doesn't count. Be honest, not kind.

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

**Section scorecards:** as in CRV-03, give each of the six sections its own 19-area scorecard (n/a where an area doesn't apply): 1 Soldier brain and C++ · 2 Soldier bodies, animation and hits · 3 Networking, sessions and saves · 4 Combat and waves · 5 Vehicles and flight · 6 World, loading and interface. The master 19-area total out of 190 is the headline number.

## Deliver to `C:\Users\costa\OneDrive\Project Reach\Gemini Drops\CRV-04\`
- `CRV-04_SCORES.json`: same shape as your CRV-03_SCORES.json (`"review":"CRV-04-Gemini"`, `"build":"main e7219965"`, `reviewer_model`, `sealed_utc`, `areas[19]` with evidence, `total`, `max: 190`, `systems{7}`, `sections[6]`, `top10`, then `comparison` with your CRV-03 numbers and the findings check, filled after the seal).
- `CRV-04_REVIEW.md`: master table, system table, six section scorecards, top 10, then the delta table and findings check vs CRV-03. Under ~40 KB.
- `DONE.txt` last (one line: total /190, /100, sealed time, model).

## Questions
Only if something is truly unclear: one file per question in `C:\Users\costa\Project Reach - Installation 00\Gemini Questions\`, named `CRV04_G_Q<n>_<topic>.md`. Keep going on everything else while you wait.

## Rules
Read only. Don't run Godot and don't write anywhere except your drop folder, your question files, and your own `Experiments\crv04_gemini\` if you export a code copy.

## Already decided, don't ask
Which code (commit e7219965, read via git), the rubric and bar (unchanged), blind-then-compare order, where files go, models (Carbon High for judgement, Neon helpers for simple work).
