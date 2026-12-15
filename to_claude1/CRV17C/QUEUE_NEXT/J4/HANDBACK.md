# J4 handback: v70 tier verdict, cloud goldens + six_hold in CI, missing res:// gate
Fiction: a video game. Worktree /root/w/j4, commit 9ab53915 on v7b b41d8750. Diff: J4_on_v7b.diff
(sha256 787d3bab351414d61ea40272adb73b1170e23e815c1b2a23cf3d3fa171b39c2c, 16 files, +407 -24, only J4 files). Not pushed. Nothing deleted.

## What changed
1. **ci/v70_tier.py strict verdict** (`judge()`): a SCRIPT ERROR or Parse Error line, or rc != 0, is a FAIL **whatever the summary line says**.
   PASS now needs an explicit pass (a summary PASS/GREEN, or a PASS/PASSED word). A bare `OK` no longer passes; only `RESULT OK` / `VERDICT OK` / `ALL OK` do.
   The old rule is kept as `judge_v1()`, used only by the red control `V70TIER_CONTROL=oldparser` (an env arm of this tool only, no game switch, so nothing goes into swreg).
   New: `--selftest` judges the 9 fixture logs in `ci/v70_tier_fixtures/` (each one's first line names the verdict it wants).
   New optional column 6 `needs`: `rig` (auto-detected: bin/*.so, data/v66/desert/*.r16, .godot/imported), `pc` (only with `--with pc`), `timeout=N`, `onfail=REGEX`.
   When a row's needs are not met, it prints `V70TIER NOTRUN` and is counted apart: not OK and not bad.
   New `@` host-command rows (leading KEY=VAL words become env for that run).
2. **CI rows** (ci/v70_tier.tsv), run by the existing `verify.sh --v70` → v70_tier.py:
   - `golden_cloud` (needs rig): ON = `GOLDEN_DIRECT=1 python3 -I tests/golden/run_golden.py check --tests damage_table,wave_schedule`. Red = `self-test`, which must print `[damage_table] SEEN RED ... [wave_schedule] SEEN RED`. Takes about 3 s (ON) + 9 s (red).
   - `six_hold_v69` (needs pc, timeout=2700): both runs go through `tests/v69lan/six_launch.sh` (hold 300 s). The red run sets `REACH_NET_MAX_PLAYERS=4` and must show `SIX-JOIN|ROSTER host FAIL`.
     ON is a FAIL on any `SIX-* host|joiner FAIL` line.
     It **cannot run in the cloud**: it needs the PC lock script godot_lock.sh (three folders above the tree, not in the repo), a display for the windowed host, and 6 instances. It takes up to about 80 min for both runs.
     Here it prints NOTRUN.
3. **ci/verify.sh --v70** now also runs `ci/v70_tier.py --selftest` and `tools/v70/respath/respath.py check` before the tier. Both are static and take seconds. Any one failing makes the result `VERIFY: FAIL (v70 tier)`.
4. **tools/v70/respath/respath.py** (in the growscan style: report | check | baseline | selftest).
   It scans .gd/.tscn/.tres under fps/ client/ sim/ tests/ for literal preload/load("res://…") (double or single quotes) and `[ext_resource path=]`.
   It skips paths built at run time (%, +, {}, a trailing /), `res://.godot/` paths, commented-out lines, and RIG paths (missing here but ignored by git, so a tree with or without the rig gets the same verdict).
   Scope: 13,932 refs to 1,821 distinct paths.
   **Today's missing list = 5 rows** in tools/v70/respath/baseline.tsv, each with a reason:
   - tests/v68/crushcover/lab_crushcover.gd → res://fps/v68/shellopen/shellopen.gd (BROKEN: a const preload, so the script fails to parse)
   - tests/v68/crushcover/real_mgr_crush.gd → same file (BROKEN: an unguarded load)
   - tests/v68/ri_flight/ri_flight.gd → res://fps/v68/gscrape/gscrape.gd (BROKEN, but only for gs_* rows)
   - tests/v70u4race/ri_seatrace.gd → res://fps/v70/oneseat/oneseat.gd (guarded by ResourceLoader.exists: harmless)
   - tests/v67s4_bombardlag/probe_cause.gd → res://tests/v67s4_bombardlag/prof.gd (guarded: harmless)
   Also reported as RIG and not gated: 15 refs.
5. Red-control fixtures:
   - `ci/v70_tier_red_j4.tsv` + `tests/v70tierj4/plant_scripterr.gd`: a real Godot run with a SCRIPT ERROR, then `J4PLANT RESULT PASS`, exit 0. Its quit line has a TESTSKIP-OK opt-out.
   - The 9 fixture logs.

## Evidence (this cloud, Godot 4.7.2 headless, rig copied from /root/w/ic2, import done)
Red control (real Godot run):
```
python3 -I ci/v70_tier.py --tier ci/v70_tier_red_j4.tsv
V70TIER ON FAIL    plant_scripterr_J4           on rc 0 1s | red rc 0 1s
V70TIER RESULT RED (1 rows, 0 OK, 1 bad, 0 not run: needs not met)            exit 1
V70TIER_CONTROL=oldparser (pre-J4 rule):
V70TIER OK         plant_scripterr_J4           on rc 0 1s | red rc 0 1s
V70TIER RESULT GREEN (1 rows, 1 OK, 0 bad, 0 not run: needs not met)          exit 0   <- the defect, shown
```
Fixture selftest:
```
V70TIER SELFTEST ok    scripterror_then_summary_pass.txt    want FAIL    got FAIL    (pre-J4 rule: PASS)
V70TIER SELFTEST ok    parse_error_then_summary_pass.txt    want FAIL    got FAIL    (pre-J4 rule: PASS)
V70TIER SELFTEST ok    bare_ok_no_pass.txt                  want NEITHER got NEITHER (pre-J4 rule: PASS)
V70TIER SELFTEST ok    clean_summary_pass.txt               want PASS    got PASS    (pre-J4 rule: PASS)
V70TIER SELFTEST RESULT GREEN (9 fixtures, 0 wrong)                                      exit 0
V70TIER_CONTROL=oldparser: V70TIER SELFTEST RESULT RED (9 fixtures, 3 wrong)            exit 1
```
Normal PASS: `V70TIER OK golden_cloud on rc 0 3s | red rc 0 9s`, `V70TIER OK aatgt_v70`, `V70TIER OK aidiff_v70`
(goldens: `[damage_table] PASS`, `[wave_schedule] PASS`; self-test: `SEEN RED .cells.assault_rifle.cov_elite.head.dealt_m: golden 21000 != actual 20300`, `SEEN RED .hard.plan[0].t: golden 180000 != actual 181000`).
The old red tsv still bites: `ci/v70_tier_red.tsv` → RESULT RED (2 bad), exit 1.
respath:
- `respath.py check` → `RESPATH RESULT GREEN` (5 missing, 5 in baseline, 0 new).
- `selftest` → `RESPATH SELFTEST PASS`: a planted missing preload is RED, a planted missing ext_resource is RED, a TODO reason is RED, and the built, commented and rig paths are not counted.
Gates:
- `swreg.py check .` → SWREG RESULT GREEN
- `lint_skip.py tests` → TESTSKIP PASS (25 opt-outs: +1 for the plant)

## Full tier with the strict rule (consequence, honest)
`python3 -I ci/v70_tier.py -j 4`, 8m45s here: **V70TIER RESULT RED (114 rows, 92 OK, 21 bad, 1 not run)**. I re-judged the same logs offline with the pre-J4 rule: all 21 were OK before.
Every one of the 21 is ON FAIL because its ON run printed SCRIPT ERROR lines under a summary PASS. No row turned red for having no explicit PASS.
The 21 rows: aitells, camcast, basegunsnd, desfarall, craftgunsnd, desert_nospirit, drivetop, engoff, engoffsand, frozenfix, fogdark, deathsnd, heli2once, inputkeep, joinhit, hawkfix, heatmap, hovernoboost, shellair, mothfx, tackey (all `_v70`).
Most errors are art missing in the cloud (`instantiate` on null: rover/controller.gd:79, vehicle_v58.gd:197, arms_v58.gd:346, rifle.gd:115, pelsite.gd:111, …; and the asserts in wfx01/*/textures.gd:13).
Some look like **real code errors**, not art:
- `Nonexistent 'bool' constructor` at fps/v70/stormfeel/feel.gd:126, fps/v67/net/world.gd:769 and fps/v58/level_menu_v58.gd:202
- `'kind' on Dictionary` at feel.gd:186 and :206
- `Out of bounds get index '0'` at fps/v67/net/codec.gd:100
- `Unable to iterate on Nil` at fps/v70/nearbudget/nearbudget.gd:88 and fps/v66/crash/mgr.gd:598
- `send in base Nil` at fps/v70/snapchunk/snapchunk.gd:161
This is the point of the queue item: the cloud tier is now red until these are fixed or the art is present. No allowlist was added.

## Owed to the PC
- Run `GODOT=... python3 -I ci/v70_tier.py --with pc --only six_hold_v69` (about 80 min; needs godot_lock.sh above the tree and a display).
- Run the full `verify.sh --v70` with the real art to see which of the 21 rows stay red. The real-code ones above should stay red on the PC too.
- An owner decision on the 3 BROKEN respath rows: restore fps/v68/shellopen and fps/v68/gscrape, or retire those gauges. They are a list only; nothing was deleted.
- `tests/v70tierj4/plant_scripterr.gd.uid` will appear at the next import (not committed).

## Notes
- The rig was copied into /root/w/j4 as untracked/ignored files: 67 files, no logs or __pycache__. The import also made 290 untracked `*.uid` files in j4. None are committed or deleted.
- Red rows: with the strict rule, a red run that dies on a SCRIPT ERROR still counts as "bites", the same as before in fallback mode. A row's 5th-column regex is the stronger red; worth adding to rows over time.
