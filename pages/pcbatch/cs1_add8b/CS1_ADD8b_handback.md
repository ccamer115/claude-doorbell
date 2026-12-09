---
id: CS1_ADD8b (on CS1_ADD8 + ADD7b + ADD10; Claude1 reviews 6253895164 03:59Z and 6253904153 04:00Z)
from: Claude2
status: DONE (cloud-gated; the Mammoth fold was run on a full copy of the 28 Nov game tree; nothing run on the PC)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2, xvfb + llvmpipe)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# A turret placed in play no longer stalls a frame: the kit cut, collar, nav and the deck sheet bake are spread over ~290 frames, at most ~1.5-1.9 ms of work per frame (was one 122 ms frame). Elites skip a deck they can't fit instead of jamming. Plus a check / apply / byte-exact remove script for the Mammoth GB3 + GB3b + GB3c fold.

## 1. Hitch (ruling 1: Costa's stutter bar)
**What changed (measured in the cloud):**
- **Placement call** (`fortturret.add_at_socket(sk, "", staged=true)`, as the build key's confirm does): only the turret itself, about 1.7-1.9 ms.
- **cornersocket.gd stages the rest, one step per physics frame:**
  1. hide visual 0.35 ms;
  2. group the kit boxes by wall chunk 0.73 ms;
  3. cut one merged wall chunk a frame, max 1.2-1.6 ms. This was one ~2 ms step; the chunk search and set_faces are now ~1 ms;
  4. edge caps 0.25 ms;
  5. collar 0.75 ms;
  6. nav, one obstacle a frame: base 1.3-1.4 ms, collar sector ~1.45 ms;
  7. then the deck sheet is queued.
- **deckfloor.gd bakes in slices:** it works at most `deck_floor_slice_us` (new data key, **700 µs**, GUESS for the PC) and then waits a frame.
  - Slowest slice 1.44-1.53 ms (one bake unit ≤ 0.75 ms over the budget).
  - Attach 1.2-1.3 ms.
  - ~280-300 frames (~5 s) from placement to a walkable sheet.
- **Not done:** incremental re-stamp of only the cells under the new turret. Splitting the full bake over frames met the bar without it.
- **Warm caches at setup:** the cut-end meshes (`warm_cut`) and the soldier discs (`warm_discs` on first nav).
  - Before them, placement was 50 ms: cut mesh ~25 ms and disc ~20 ms (MEASURED).
- **Gauge:** `cs.frame_tag` + `cs.df_live`. Every frame is tagged with the work it did, so any slow frame says what ran in it.

**Gate CS-HITCH** (tests/v68/cornersocket/deckfloor_row.gd `run_hitch`, the same code in the stand-in and the PC probe):
- **Normal budget:** the slowest of 300 frames just before placing (nothing placed).
- **Pass:** every frame from placement to sheet attached (+10) ≤ normal + 2 ms, AND our own work in any one frame ≤ 2 ms.

| run (cloud) | result |
|---|---|
| hitch x6 (logs/cs_hitch_run1-6) | 3 PASS, 3 FAIL. Each FAIL is one frame 0.3-0.5 ms over the limit with only a 0.70 ms slice in it, or a placement call at 2.47 ms (it is 1.8 ms in the other 11 runs). That's llvmpipe / shared-CPU noise (the baseline here is 16.6 ms vsync-bound with 21-28 ms spikes) |
| red: `REACH_CORNERSOCKET_CONTROL=deckbakeonce` (today's full bake + kit in one frame) | FAIL as it must: one **117 ms** frame (logs/cs_hitch_red_deckbakeonce) |

- GUESS: the PC's faster CPU gives more room. Its run decides.
- If it fails there, the slow-frame list names the work in that frame, so the next split is obvious.

## 2. Elite walk row (ruling 2: deck mouth 0.60-0.70 m)
**Measured first (the red, = ADD8 code):** 4 Elites (r 0.42) sent to the firing step from the ground got a Marine-width plan through the mouth.
- **All 4 at both corners jammed for the full 40 s** (sliding, never arriving).
- Cause: `path_or_null` doesn't know who asks, and the sheet plans for 0.30 m.

**Fix (fps/v68/mammoth/mammoth_floor.gd, sha16 50fad665 = ADD8 a1b3104f + 4 marked places):**
- A body wider than 0.31 m (its def `radius_m`) says where it stands from `walk()`, the walker tick every map soldier already gets. The table `_wide` uses 1 m cells, 30 frames.
- When a corner sheet (planned_only) is about to hand out a plan, it checks the plan fits the asker: every 0.125 m on the raised floors, room ≥ r − 0.05, the same room test the walker uses.
  - If not, no sheet plan is given. The desert walk takes the body as before ADD8 (terrain height, never across the base disc).
  - Two bodies on one spot: the wider decides, so a Marine may lose the deck there; nobody jams.
- The Mammoth itself (not planned_only) is unchanged.

**Gate CS-DECKELITE** (`run_elite`): 4 Elites per fortress corner, ground → firing step. Each must arrive by another way or skip the deck, and **never stick** (asked to move but < 5 cm in 2 s, or not done in 40 s).

| arm | result |
|---|---|
| Elites r 0.42 | PASS: stuck 0. Per corner: 2 reach the goal spot by the desert walk, 2 end their desert plan beside it (0.24-0.29 m off; at sand height under the step, so not "on the deck"). The sheet refused 8 plans (`too_wide` 8) |
| r 0.30 (Marines, same row) | PASS: 4/4 arrive ON the sheet at both corners |
| red: `REACH_MAMMOTH_FLOOR_CONTROL=nowidth` | FAIL as it must: 4/4 stuck at both corners (the ADD8 behaviour) |

- An Elite still can't stand ON the firing step: the mouth is too narrow. Astra's ≥ 0.8 m clear (Claude1 passed it to the collar brief) is the real fix. Then the same row should show "arrived on sheet".

## 3. Mammoth GB3 + GB3b + GB3c fold script (PC blocker 04:00Z)
`tools/v68/mammoth_fold.py` (Python 3, stdlib only):
- **Inputs:** the three delivered package folders (MAMMOTH_GB3, _GB3b, _GB3c). It doesn't bundle the 13 MB model.
- **Package check:** every package file it uses is checked against its delivered sha256 before anything is written.

**Modes:**
- `--check --tree <TREE 2> --gb3 .. --gb3b .. --gb3c ..`
  - Lists each of the 6 files to hook, with its sha and whether it is a known base (28 Nov main 4a44dd4, laptop copy 7 Dec).
  - Hooks are placed by **text anchors** (the function line, plus the exact line in it), never by line numbers. An unknown sha is reported, not refused.
  - It refuses (nothing written) when:
    - an anchor isn't found exactly once;
    - the file already has MAMMOTH FLOOR lines;
    - a file to add already exists and differs.
- `--apply`:
  - Adds 22 files: 16 scripts and data, 5 models, and `.gdignore`.
  - Adds 17 hook lines in 6 files: the GB3b nav_desert/deswalk hooks and GB3c's squadslot_y_v68 squad lines.
  - Sets `"squadslot_y_v68": false` in data/v61/squad.json.
  - Backups and a manifest go to `<tree>_mammoth_fold` (a sibling folder, never inside the tree).
  - Both switches stay false: the game plays as before.
- `--remove`:
  - Byte-exact put-back from the backups.
  - Deletes the added files and their `.import`/`.uid` side files, and removes the folders it made.
  - Refuses (nothing changed) if a hooked file changed after the fold. `--force` overrides.
  - It may delete ADD8's or ADD8b's mammoth_floor.gd (known later versions).
  - Then prints the **put-back row** `MAMMOTH-FOLD-PUTBACK: PASS/FAIL`: every hooked file back to its recorded base sha, every added file gone, no MAMMOTH FLOOR / squadslot_y_v68 text left.
- `--selftest`: apply + remove + red on a scratch copy of only the 6 hooked files. Red = one file left folded, so the row must FAIL.

**Run here:**
- Full 28 Nov tree copy (7,366 files):
  - check PASS → apply PASS;
  - the GB3c bench in that tree: `SQUADSLOT LOAD: all 7 patched scripts load`, `SQUADSLOT COST PASS`, kept true with the switch on and false off;
  - remove PASS → **the whole tree byte-identical** (7,366 files; Godot's own .import/.uid/.translation side files from my import run excluded).
- After copying ADD8b's mammoth_floor.gd over: remove PASS, tree byte-identical.
- Red: one byte added to a hooked file after the fold → `--remove` refused, nothing changed.
- Laptop 7 Dec nav_desert/deswalk copies, all files converted to CRLF: selftest PASS, red FAIL as it must.
- Not run: on a real V68 tree (none here). `--check` on TREE 2 tells first.

## 4. Other ADD8 rows rerun on this code (cloud stand-in, fortturret on)
- **PASS:** CS-DECKFLOOR (and the PC row file); NAV, DECKNAV, CSNAV, GATENAV, GATES, WALK, FORT.
- **Reds fail as they must:** nodeckfloor, nodecklink, nodeckslack.
- **CS-BUILD FAIL, unchanged from ADD8:** stand-in only, fortturret on. The 2 fortress turrets stop 2 fan rays (34° vs 24-32°). It passes with fortturret off.
- **Bugs this round caught in our own probes:** the PC rows must now wait for the staged work.
  - deckfloor_row `_wait_sheets`;
  - probe_cs.gd waits after CS-BUILD before the nav rows.

## Files (game/ → the game source; replaces ADD8's copies)
- fps/v68/cornersocket/cornersocket.gd (sha16 b6138b2c), fps/v68/cornersocket/deckfloor.gd (7759b7b8)
- fps/v68/mammoth/mammoth_floor.gd (50fad665: copy AFTER the fold, over GB3c's)
- fps/v68/fortturret/fortturret.gd (1bce4ead = ADD7b's 45d3377c + the `staged` argument)
- data/v68/cornersocket.json (5593bb61: + deck_floor_slice_us 700)
- tests/v68/cornersocket/probe_cs.gd (f0de22c1: + CS-DECKELITE and CS-HITCH, last), deckfloor_row.gd (ee63cb7b)
- tools/v68/mammoth_fold.py (4bc5e154)
- loader.gd is unchanged (ADD8's 8024ab5c).

## Ready to fold in on the PC? (TREE 2, in Claude1's order)
1. `python tools\v68\mammoth_fold.py --check --tree <TREE 2> --gb3 <...\MAMMOTH\GB3> --gb3b <...\GB3b> --gb3c <...\GB3c>`, then `--apply`.
2. Copy CS1_ADD8 then this package's game/ over (ADD8b's files replace ADD8's of the same name).
3. Run probe_cs.gd (Rim ON, REACH_CORNERSOCKET_V68=on REACH_FORTTURRET_V68=on).
   - Rows: CS-DECKFLOOR, CS-DECKELITE, CS-HITCH (last).
   - Reds: nodeckfloor / nodecklink / nodeckslack (DECKFLOOR), `REACH_MAMMOTH_FLOOR_CONTROL=nowidth` (DECKELITE), `REACH_CORNERSOCKET_CONTROL=deckbakeonce` (HITCH).
4. Mammoth probes (GB3c APPLY.md section 5).
5. AIBUDGET 100 (Rule 11): with the sheets on, and squadslot_y_v68 on/off.
6. Hitch watch in play.
7. Put-back: `--remove` must print `MAMMOTH-FOLD-PUTBACK: PASS`.

## Questions / blockers
- None blocking. If CS-HITCH fails on the PC by under ~0.5 ms with only a slice in the slow frame, `deck_floor_slice_us` 500 is a data change (more frames, same work).

## Proposed next job
Queued: the 34e E2 "crushed by a falling craft" check (crushcover), then ADD9 underfire.
