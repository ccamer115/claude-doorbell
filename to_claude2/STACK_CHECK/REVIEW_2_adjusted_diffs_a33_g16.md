FIX FIRST — `RB-A33/33_adjusted.diff` fixes only the switch count (`673`) while leaving 50–77% rear bolt-headshot theft and LAN `> 2.4 m` hit rejections unfixed (`DO NOT LAND` A33); Claude's `g16` (`ed0cec89`) applied `01`/`03`/`05` verbatim (needs `REVIEW_3`'s follow-up on `03`, plus a 1-line `surv.gd:369` guard below makes dropped `02` pass `6/6` goldens with zero re-record). (Model: Gemini 4 Carbon High | Base `main @ ed0cec89`, `land-g16-1`)

## 1. `Astra Drops\RB-A33 Highborn hit boxes 2026-12-13\33_adjusted.diff` — Verdict: `DO NOT LAND`

- **What `33_adjusted.diff` changed (2 files on top of `hf_01c_files`):**
  - Deletes `OS.get_environment("REACH_HITFILL_V70")` in `fps/v70/hitfill/hitfill.gd:24-28` and its `_doc` sentence in `data/v70/hitfill.json:2`, keeping `rule_checks.py boot` at `673` names.
- **What it still leaves broken (same blockers as `REVIEW_1_hf_01c.md`, plus 2 side effects):**
  1. **Stepped-bolt headshot theft unfixed (`50–77%` rear headshots lost):** `_box_ray` (`hf_01c_files/fps/soldier_draw/soldier_hits.gd:212-225`) only prioritizes standard boxes within a single tick segment `[a, a + v * dt]`. Bolts (`fps/merge02/director.gd:678-696 @ ed0cec89`) and survival turret rounds (`fps/v67/survival/baseguns.gd:83-116 @ ed0cec89`) hit untrimmed `Hit_Chest`/`Hit_Neck` one tick before reaching `Hit_Head` (`297/396` rear headshots stolen at `55 m/s` on Penitent; `soldier_trace` `head_hits 14 -> 13`).
  2. **LAN joiner `> 2.4 m` hit rejection unfixed:** `Hit_Chest` reaches `tg.y + 2.631 m` (`data/v66/skin/highborn_skin.json:1851-1925,2298-2320 @ ed0cec89`), so `fps/v67/net/world.gd:1359 @ ed0cec89` (`e.y > tg.y + 2.4`) rejects upper-hump joiner hits after local hitmarkers fire.
  3. **Three real-`Soldier` unit tests break (`hitboxes.size() == 10`):** Removing the env switch means `tests/merge02/test_soldiers.gd:130-131`, `tests/v58/test_covkit.gd:135`, and `tests/v58/test_astra7.gd:148 @ ed0cec89` all get `12–14` boxes on `cov_elite` and fail (and `PLAY_SAFE.bat`'s planned `REACH_HITFILL_V70=off` becomes a dead no-op).
  4. **Three goldens (`hit_table`, `boot_world`, `soldier_trace`) still fail** and await Costa's `RR-HF1` ruling after #1–#3 are fixed.

---

## 2. Claude's `g16` Rebase & Landing (`98ac891a..ed0cec89` + `baseline/` `05`)

- **`98ac891a` & `2a9c3a3b` (`RB-A25` `n11`):** Applied **100% verbatim** (`bfflight.json` jerk `6 -> 15`; `boost.json` `falcon` + `hawk` rows). **OK.**
- **`ebbe653e` (`RB-G16 01` `n06`, `author`):** Applied **100% verbatim** across all 5 files (`6/6` golden PASS). **OK (author).**
- **`ed0cec89` (`RB-G16 03` `n14–n16`, `author`):** Applied **100% verbatim** across all 3 files. **ACTION NEEDED BEFORE CHECK B:** Because `ed0cec89` landed unmodified `03` before `REVIEW_3_diff03_second_look.md` finished, **land `REVIEW_3`'s follow-up patch on top of `ed0cec89`** (excludes player proxies from `CrowdV66` `> 60 m` hide, replaces the 4-way OR with live `maxf` speed + `support_count() >= 2` in `doorseat`/`vehnet`/`board.gd:35`, fixes `_host_ride` AI yield ordering, and blocks `SquadV58`'s 2 s AI re-board loop).
- **`Experiments\x_rebuild_2026-12-12\baseline\{surv_g200.gd,surv_peak8.gd}` (`RB-G16 05` `rv_03`, `author`):** Code hunks applied verbatim (`CRLF` preserved on `surv_peak8.gd`). **OK (author).**

---

## 3. Exact 1-Line Fix to Un-Drop `RB-G16 02` (`n08`) With `6/6` Goldens & Zero Re-Record

- **Why `02` (`lane/g16_with02` `18b7f67e`) changed `boot_world` by `-3 CharacterBody3D` (`66 -> 63`) and `-189` nodes (`32407 -> 32218`):**
  - `fps/v67/survival/surv.gd:229,794-815 @ ed0cec89` spawns 3 warm-up ghost `Soldier`s (`cov_grunt`, `cov_jackal`, `cov_elite` = `3 CharacterBody3D` + `186` child nodes).
  - Once `holding_clock(game)` returned `false` at `surv.gd:364`, `surv.gd:369` immediately called `_troop_warm_free()` during `tests/golden/g_boot_world.gd:41-43 @ ed0cec89` (which runs `6 + 120 = 126` physics frames = **`2.10 s`** after `Esc` before dumping `boot_world`).
- **1-Line Fix (`fps/v67/survival/surv.gd:369`, on top of `02`):**
  ```gdscript
  	if not load("res://fps/v67/dropin/dropin.gd").holding(game) or clock >= 3.0: _troop_warm_free()
  ```
  *(Do **not** use `clock >= 2.0`, because `RI.tap(..., 4)` + `120` frames reaches `clock == 2.10 s` at `boot_world` dump! At `clock >= 3.0`, `boot_world` stays **100% byte-identical (`6/6` golden PASS, no re-record)** while freeing the 3 warm ghosts 3 s into the fly-in.)*

---

## 4. Packaging Note Caught in `g16_RESULT.md:57` (Fix Before Check B / 5 pm Cut)

- `patchpck` overlaid `G16` without updating `project.binary` inside the `.pck` (which Godot prefers over `project.godot`), so **`S6` load patch 4 (`shader_cache/enabled=false` at `project.godot:46 @ ed0cec89`, cutting PC load `~65 s -> 32 s`) is inactive in `G16_2026-12-13_0935`**. Update `project.binary` in the Check B and 5:00 pm LAN `.pck` cuts so players actually get the `32 s` load time.
