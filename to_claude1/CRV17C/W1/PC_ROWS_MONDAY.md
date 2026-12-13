# W1: PC ROWS FOR THE MONDAY TERRAIN/NET SWITCHES (13 Dec ~19:30Z, cloud). Ranked: most value first. Fiction: a video game.

**Tree:** 8d973774 + main 895bbfae + I5 v3, plus each item's Monday diff as listed. Order: M7, then N2 (`git apply --3way` after M7), then T1 F3 / F5 / F4, U1, M6, and the P4 arm 2 code when it exists.
- `G` = the PC's Godot 4.7.2 exe. Windows cmd, run from the tree root. `set` lines go in the same console before the command.
- **Perf rule (Claude1, standing):** frame and draw numbers are pck vs pck on the same perf_game walk as the reference (1412 pck: 114 fps / ~11.1 ms), with no timed rows under contention.
- **Quiet** = nothing else heavy on the PC. Avoid Claude1's no-timed windows (19:45-20:15Z, 23:00-23:40Z).
- **Timings are guesses**, including load time.
- **"Laptop OK"** = no timed number is read, so the laptop can run it. Laptop caps apply: one Godot at a time, health check first, no two desert games.
- Each switch's **red** is its env var set to off. Rows 1-3 are switches that are **ON in data** (M7, N2, M6): if they land Monday they ship on, so their rows come first.

## Summary (ranked)
| # | Switch (item) | Row | Who | Quiet PC? | Laptop OK? | Est. min | Pass number |
|---|---|---|---|---|---|---|---|
| 1 | rockvary_v70 + rockfade_v70 (M7 + N2), ON in data | Frame row: perf walk ON vs both off | PC runner | **yes** | no | 25 | frame delta <= +0.3 ms; boulder draws in view <= ~60 |
| 2 | M7 + N2 | Look and pop-in walk + fly (Costa's eye) | Costa (PC or laptop) | no | **yes** | 15 | no boulder pops in within 900 m; fade edge not distracting |
| 3 | M7 + N2 | Fit gauge with the real rock meshes + RockCell count | PC runner or L0 | no | **yes** | 15 | 0 mismatched; undrawn bodies 0 % (M7+N2); RockCell count equal ON/off |
| 4 | stormq_v70 (M6), ON in data | PC-STORMQ-1 survival to 20:00 + off control | PC runner or L0 | no | **yes** | 21 + 21 | exactly 1 stand-down line at 20:00, D = id count, alive > 0 |
| 5 | ringvar_v70 (T1 F3), OFF | Draw/perf A/B + 360 pan + r 1,000 m flyover | PC runner | **yes** | no | 30 | draw delta <= +60, frame delta <= +0.3 ms |
| 6 | ringvar_v70 | No-snag: on foot and Warthog 20 m/s | PC runner or L0 | no | **yes** | 20 | 0 stuck, 0 float, 0 invisible wall, 0 false hop |
| 7 | ringvar_v70 | Look stills of 4 sectors (Costa) | Costa | no | **yes** | 10 | Costa's call; cliff pieces read as boulders, or zero their mix |
| 8 | ringvar_v70 | AI cover / nav clip check in a desert fight | PC runner or L0 | no | **yes** | 15 | 0 squads clipping into scaled rocks |
| 9 | ringtor_v70 (T1 F5), OFF | Draw row at Anvil-W and at T4 + look at one tor | PC runner (+ Costa look) | **yes** | look only | 20 | about +8 draws, about +0.1 M primitives; one solid tower |
| 10 | ringtor_v70 | nav_index check: desert fight near T4/T7 | PC runner or L0 | no | **yes** | 15 | 0 soldiers stuck on or walking through a tor |
| 11 | rockwatch_v70 (U1), OFF | LAN host physics ms, joiner driving 800 m out | PC host + laptop joiner | **yes** (host) | joiner side | 20 | physics ms delta <= +0.5 ms per tick; 0 refused clean drives |
| 12 | rockbake_v70 (P4 arm 2), OFF | Fly-over clip + 15 stills | PC runner + Costa | **yes** for the clip | stills yes | 20 | **BLOCKED:** the shader/loader diff isn't built yet (doc + bake only). Kill Tue 15 Dec |
| 13 | ringcover_v70 (T1 F4), OFF | merge + bake_nav + stamp, then draw + walk | PC runner | bake no, draw yes | no (live ridgefix height is PC-only) | 15 + 25 + 20 | **HOLD:** F4 stays OFF until the pocket routes exist, then `place` re-runs |
| 14 | ringstrip_v70 (T1 F2 v2) | to be added when the diff lands | - | - | - | - | **NOT LANDED:** T1_F2 claimed by another thread 19:02Z, no README yet |

**If the PC has one quiet hour:** rows 1, 5 and 9 back to back: the same perf walk, four A/B arms, one pck. Run rows 2-4, 6-8 and 10 on the laptop or by Costa.

---
## 1. M7 + N2 frame row (rockvary_v70, rockfade_v70; both ON in data)
- **Env:** A = data default (both on). B = `set REACH_ROCKVARY_V70=off` and `set REACH_ROCKFADE_V70=off`. Reds: each env set to off.
- **Command (per arm; Rim ON as in the V68 bats):**
  `set REACH_DESERTRIM_V67=on` and `set PERF_NOVSYNC=1`, then
  `"%G%" --rendering-driver opengl3 --path . --script res://tests/v66desert/perf_game.gd -- --secs=60`
  For a cut, use the pck with the same walk.
- **Read:** the mean frame ms from the readout, plus Monitor RENDER_TOTAL_DRAW_CALLS / PRIMITIVES / OBJECTS.
- **Pass:** A - B frame <= +0.3 ms. N2's in-range boulder draws are ~40-55 per 90° view (cloud count), against the 2,000 ceiling.
- **Watch:** N2 makes many smaller batches (256 m cells). If draws jump past ~+100, raise `cell_m` in data/v70/rockfade.json to 512.

## 2. M7 + N2 look and pop-in (Costa)
- **Same build, by hand:** walk 2 min and fly 2 min over the rock fields, A vs B.
- **Pass:** no boulder "appears from nowhere" inside 900 m with A, and the far fade edge isn't distracting. Fade SELF may dither at ~1 km; the knob is `fade_margin_m`.
- **Look (M7):** sizes, slabs, talls and tilts read as natural rocks.
- **Reds:** as row 1. B shows today's pop-in.

## 3. M7 + N2 fit gauge with real meshes (laptop OK)
- **Commands:**
  - `set FIT_ARM=on`, then `"%G%" --resolution 320x240 --path . -s res://tests/v70rockvary/rockvary_fit_gauge.gd`
  - then `set FIT_ARM=off` and `set FIT_ARM=red_unitbody`.
  - Plus `"%G%" --headless --path . -s res://tests/v70rockfade/ri_rockfade.gd` and `-s res://tests/v70rockvary/rockvary_gauge.gd`.
  - Needs M7_ADD1_fitgauge_on_M7.diff applied.
- **Pass:**
  - on: 0 mismatched;
  - red_unitbody: FAIL (seen failing);
  - with N2: bodies for undrawn rocks = 0 % (cloud: 7,123 -> 0);
  - ri_rockfade PASS (NEAREST >= 900 m, MISS50 0);
  - rockvary RV-1..5 PASS.
- **RockCell check (M7):** desert row twice (default and `REACH_ROCKVARY_V70=off`). The count of `RockCell_*` nodes must be equal.

## 4. PC-STORMQ-1 (stormq_v70, M6; ON in data). Full text: CRV17C/Q2/PC_ROW_stormq.md
- **Build:** the cut's PLAY.bat (survival) + M6. Let the waves run to 20:00 with troops alive; no time scale.
- **Read from godot.log:** `STORM WAIT` / `STORM WAIT over` pairs, `SURVIVAL 20:00 ENDLESS stand-down: D ...`, `ENDLESS starts`, and alive A near 20:00.
- **Pass:** exactly 1 stand-down line at 20:00-20:01, D = number of ids, ENDLESS starts follows, A > 0. If A = 0 the row is VOID.
- **Off control:** `set "REACH_STORMQ_V70=off"`. No STORM WAIT and no stand-down lines; ENDLESS still starts.
- **PLAY_SAFE needs `set "REACH_STORMQ_V70=off"`.** Without it, PLAYSAFE goes RED (Q2).
- **Result line:** `PC-STORMQ-1: PASS|FAIL|VOID|N/A D=<n> ids=<...> alive@20:00=<A> storms=<pairs> survend_off=<yes|no> | OFF control: lines absent yes|no`

## 5. ringvar draw/perf (T1 F3; OFF in data)
- **Env:** A `set REACH_RINGVAR_V70=off`, B `set REACH_RINGVAR_V70=on`.
- **Command:** row 1's perf_game walk per arm, plus by hand a slow 360° pan from the Anvil wall top and a flyover at r 1,000 m.
- **Read:** draws, primitives, frame ms.
- **Pass:** draw delta <= +60 (cloud count: +36 MultiMeshes, all 900 m-culled) and frame delta <= +0.3 ms.
- The switch stays OFF until rows 5 and 6 pass.

## 6. ringvar no-snag (laptop OK)
- **B arm (on), by hand:**
  - sprint 3 foot lanes, crouch and stand behind 10 scaled sails and tilted cliff stand-ins;
  - Warthog at 20 m/s through the 90° and 180° sectors.
- **Pass:** 0 stuck, 0 floating, 0 invisible walls, 0 hops onto a rock taller than it looks.
- **Gauge (git bash):** `GODOT="%G%" bash CRV17C/T1/F3/gauge/run_gauge.sh <tree> <CRV17C dir>`. Coll PASS with rockfit on and off; `REACH_RINGVAR_COLL_RED=1` FAIL.

## 7. ringvar look (Costa)
- Phone stills of the 4 sectors, on vs off. Look hard at ramp, brow and flute shrunk to boulders.
- If they read wrong, set their `mix` weights to 0 in data/v70/ringvar.json. The top share then becomes ~0.21 (estimate).

## 8. ringvar AI cover (laptop OK)
- A desert fight with B on, near the 90° and 180° sectors, 5 min. Footprints grow up to 1.3x (sail 4.0 -> 5.2 m).
- **Pass:** no squad clips into a scaled rock. If any does, re-bake nav_index and the cover tables from the scaled `dim`.

## 9. ringtor draw + look (T1 F5; OFF in data)
- **Env:** `set "REACH_RINGTOR_V70=off"` then `=on`.
- **Command:** row 1's perf walk, plus two fixed views: at Anvil looking W, and standing at T4 (-541, 58). Read RENDER_TOTAL_DRAW_CALLS / PRIMITIVES / OBJECTS and fps.
- **Pass:** about +8 draws and about +0.1 M primitives when the tors are in view.
- **Look (Costa/Astra):** one tor from the ground reads as one rock tower, with no gaps or floating parts.
- **Gauge:** `"%G%" --headless --path . -s res://tests/v70ringtor/ringtor.gd`. PASS on, FAIL off.

## 10. ringtor nav (laptop OK)
- A desert fight drifting past T4 and T7 with tors on, 5 min. The prebaked nav_index.json doesn't know the tors.
- **Pass:** no soldier stuck on or walking through a tor. If one is, re-bake nav (bake_nav.py with the tor pieces in props).

## 11. rockwatch physics time (U1; OFF in data)
- **Host (PC):**
  `set REACH_NET_V67=host`, `set REACH_DESERTRIM_V67=on`, `set REACH_ROCKWATCH_V70=on` (arm B; arm A `=off`), then
  `"%G%" --rendering-driver opengl3 --path . --script res://tests/v66desert/perf_profile.gd -- --secs=180 --from=60`
- **Joiner (laptop):** SURVIVAL_JOIN.bat. Drive a Warthog west into the rock box (x -1,500..-476, z -1,000..24), more than 450 m from the host player, for 2 min.
- **Read:** the host's PROFSUM physics ms per tick, A vs B. The rock box is the densest spot next to Anvil (423 boulders).
- **Pass:** B - A <= +0.5 ms per tick. Cloud count: +18 typical, +110 worst bodies per joiner vehicle.
- **Also:** on a clean drive, 0 `refused a drive state` lines. With B on, driving into a rock should be refused (check by hand once).

## 12. rockbake fly-over (P4 arm 2; OFF): BLOCKED, the game code isn't written
- P4 arm 2 delivered a doc + bake script + shimmer gauge (CRV17C/P4/README.md, second_arm/). It did not deliver the shader/loader diff (~2 h; the 6 lines are in the doc).
- When it exists:
  - fly 10 s over the box at 150 m and at 400 m, `REACH_ROCKBAKE_V70=on` vs off;
  - plus the 9 eye-level pairs at 5/10/20 m from the 3 rocks in second_arm/rockao_eyelevel.json.
- **Pass:** no visible shimmer in the clip, and Costa sees the contact patch or speckle and says it helps.
- **Kill:** Tue 15 Dec end of day. If the code isn't written by Mon evening, drop the row.

## 13. ringcover (T1 F4; OFF): HOLD until the pocket routes exist (terrain-thread ruling, refill 15)
- When unblocked:
  1. `python -I tools/desert/ringcover_v70.py place` (re-run on the pocket routes).
  2. `python -I tools/desert/ringcover_v70.py merge`
  3. `set DESERT_DATA_DIR=data/v70/ringcover` and `set DESERT_PROPS_IN=data/v70/ringcover/props.json`, then `python -I tools/desert/bake_nav.py`
  4. `python -I tools/desert/ringcover_v70.py stamp`
  5. Draw row: row 1's walk, `REACH_RINGCOVER_V70=on` vs off. Expect 0 new draws, +0.88 M primitives, worst bodies 278 -> 317.
  6. Walk the foot routes to Outpost Kilo and Listening Post with it on: 0 snags.
- **Gauge:** `tests/v70ringcover/ri_ringcover.gd` RC-1..6. RC-4 is the red (stamp mismatch -> off).

## 14. ringstrip (T1 F2 v2): not landed
- Add its row from its README when CRV17C/T1_F2 delivers.
- Expected shape, from Q1: a data-only rock move off a 10 m strip (219 rocks), 0 new draws.
- Expected rows: a walk on the strips (no snag) and a look still, plus optionally a splat bake on the PC.

## PLAY_SAFE lines for these switches
```
set "REACH_ROCKVARY_V70=off"
set "REACH_ROCKFADE_V70=off"
set "REACH_STORMQ_V70=off"
set "REACH_RINGVAR_V70=off"
set "REACH_RINGTOR_V70=off"
set "REACH_RINGCOVER_V70=off"
set "REACH_ROCKWATCH_V70=off"
```
rockbake_v70 and ringstrip_v70 get their lines when their diffs land.

Sources: CRV17C/M7/README.md + README_FITCHECK.md, N2/README.md, Q2/PC_ROW_stormq.md, T1/F3, T1/F4, T1/F5 READMEs, U1/README.md, P4/README.md (second arm), K3/PC_ROWS.md (command style), Q1/Q1_COST_COUNTS.md.
