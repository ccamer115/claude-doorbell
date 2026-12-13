FIX FIRST — `WfxWarmSpot6b` + `WfxWarmOmni6b` together compile GLES3's `omni+spot` key instead of gameplay's `omni-only` key (0 `SpotLight3D`s exist in Survival), and uncached `get_property_list()` + `R7Ship` + 10 obsolete GLBs push Laptop cold load to `+2.2–4.3 s` (dropping to `+0.95–1.75 s` once fixed). (Model: Gemini 4 Carbon High | Author audit of `RB-G16/04_n18_storm_and_lit6b_rebased_b0b31650.diff`, base `main @ b0b31650`)

## 1. Honest Load-Time Cost Estimate (`@ b0b31650`, 100% Serial on `LIFT`)

`project.godot:43-46 @ b0b31650` runs `gl_compatibility` with `shader_cache/enabled=false` (`0` Godot cache files). `WFXWARM` is already the parallel long pole ahead of `WARMSWEEP` (`+395 to +589 ms` after `deswarm` in `RB-A30/evidence/green_survival.txt:133-137`), so every ms in `Diff 04` adds 1:1 to `LIFT`.

| Component (`author` Diff 04 as written) | PC Cold | PC Warm | Laptop Cold | Laptop Warm |
| --- | ---: | ---: | ---: | ---: |
| `storm_view.gd:_ready()` (`6` thunder WAVs in `data/v67/s4g.json:73-98`, `7.08 MiB` sync read) | `+0.04–0.08 s` | `+0.01–0.03 s` | `+0.07–0.15 s` | `+0.02–0.05 s` |
| `_lit6b_begin()` CPU scan (`roots=[game]` walks `32,407` nodes incl. hidden `R7Ship` + 2× `stages`; uncached `m.get_property_list()` × `~8,000` surfaces) | `+0.18–0.32 s` | `+0.18–0.32 s` | `+0.38–0.65 s` | `+0.38–0.65 s` |
| `_lit6b_collect_extra()` sync `.scn` load + instantiate (`12` GLBs = `1.22 MiB` `.scn`) | `+0.08–0.16 s` | `+0.04–0.08 s` | `+0.15–0.30 s` | `+0.07–0.14 s` |
| `_lit6b_step()` frame floor (`18–20` frames at `4/frame` + `2`-frame hold) | `+0.16–0.28 s` | `+0.16–0.28 s` | `+0.30–0.55 s` | `+0.30–0.55 s` |
| GLSL driver compiles (`storm_bolt` + `_lit6b` programs; AMD PC keeps no `OglCache`, Laptop hits driver `GLCache` on repeat boots) | `+0.40–0.85 s` | `+0.38–0.75 s` | `+1.30–2.60 s` | `+0.30–0.75 s` |
| **TOTAL AS-WRITTEN** | **`+0.86–1.69 s`** | **`+0.77–1.46 s`** | **`+2.20–4.25 s`** | **`+1.07–2.14 s`** |
| **TOTAL WITH MANDATORY FIXES + DROP #1 BELOW** | **`+0.42–0.80 s`** | **`+0.35–0.65 s`** | **`+0.95–1.75 s`** | **`+0.45–0.85 s`** |

## 2. Two Mandatory Bug / Waste Fixes Before Measuring on Laptop (`0%` Hitch Risk)

1. **Delete `WfxWarmSpot6b` (`Diff 04` `warm.gd` `_lit6b_begin`, 9 lines):**
   - Zero gameplay `SpotLight3D`s exist in Desert Survival (all `118` in `boot_world.json:244` are `R7Ship` floodlights hidden 6 km underground and disabled by `fps/v66/desert/deslight.gd:64-81 @ b0b31650`).
   - Worse, in Godot 4.7 GLES3 (`scene.glsl`), unshadowed lights (`<= 8`) specialize the base pass by `(DISABLE_LIGHT_OMNI, DISABLE_LIGHT_SPOT)`. Lighting the rig with **both** `Omni` and `Spot` compiles `omni+spot` instead of gameplay's `omni-only` key (`Experiments/x_rebuild_2026-12-12/baseline/out_f20/warm_rev3.gd:46-49,198-201`)! Deleting `WfxWarmSpot6b` makes `n18` actually warm the `omni-only` key **and saves `~0.4–1.0 s` on Laptop cold**.
2. **Cache `_lit6b_prog_key(m)` by `m.get_instance_id()` and restrict `roots` to Desert roots:**
   - Replace `roots = [game] + stages + [mhost]` with `[game.get_node_or_null("DesertGame"), game.get("soldiers"), game.get("player"), game.get("fx")] + game.vehicles + [mhost]` (matching `fps/v66/desert/desert_game_node.gd:197 @ b0b31650`, skipping hidden `R7Ship`/`CovenantCAR` and avoiding 2× `stages` traversal), and memoize `_lit6b_prog_key` in a `Dictionary`. Cuts `get_property_list()` calls `~8,000 -> ~380` (**saves `~0.50–0.95 s` Laptop CPU + `R7Ship` compiles**).

## 3. Three Best Signatures / Groups to Drop If Laptop Load Still Grows `> 2.0 s`

1. **Drop #1 (`~220–450 ms` saved on Laptop, `0%` Survival hitch risk) — The 10 obsolete/off GLBs + `StrikeV69` dish in `_lit6b_collect_extra`:**
   - Keep **only** `Highborn_skin_step4.glb` and `CTR_01_wreck.glb`.
   - Delete `CTR_01_damaged.glb` (unused at `fps/v68/fortturret/fortturret.gd:19,675 @ b0b31650`), `gun_ar_frontier_G5.glb` (`g5rifles_v68: false` at `data/v68/g5rifles.json:4`), the `data/v58/arms.json` loop (`8` obsolete `n06_a4/gun_*.glb` files superseded by `guns_v64: true` at `data/v64/guns/guns.json:3` / `ads_v58.gd:101`, with 6/8 real `guns_v64` guns already on the rack), and `uplink_factory.build_dish()` (`strike_v69: false` at `data/v69/strike.json:3`).
2. **Drop #2 (`~350–700 ms` saved on Laptop cold) — Put-away requisition-only vehicles & craft (`11` signatures):**
   - `fps/v66/desert/desert_game_node.gd:381-385,417-430 @ b0b31650` hides `25` ground vehicles (`rows_cleared_v67`) and `10` non-`Surv*` craft (`survclear_v67`) with `visible = false`.
   - Gate `_lit6b_collect_gi` on `g.is_visible_in_tree()` (except pooled `Surv*` Cicada/Dragonfly and `V58_scarab*` Titan Beetle wave roots) and drop `fade_m` (`TRANSPARENCY_ALPHA` `BoxMesh`). Zero wave-combat or storm risk; at worst a single `~15–35 ms` compile if a player buys an unshared vehicle at a pad and lights it.
3. **Drop #3 (`~300–600 ms` saved on Laptop cold) — Distant (`> 500 m`) non-Anvil static POIs (`10–13` signatures):**
   - Skip `DesertGame/Cities`, `PelSite` (`~2 km` crash trench), and `_oases_and_wrecks` (`desert_game_node.gd:87-101,150-155,210-283 @ b0b31650`). Keeps `TerrainView`, `RockCell_*`, Anvil buildings, and `CTR-01` turrets 100% warmed; only reachable if a player drives `1.5–2 km` away to a city/crash site during an `OmniLight3D` event.
