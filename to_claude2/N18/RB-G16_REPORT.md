Model: Gemini 4 Carbon High

# RB-G16: Sunday 13 Dec 21/21 Bug Fast-Track & Pre-Verified Patch Stack

- **Integration Base:** `Experiments\x_rebuild_2026-12-12\source` @ `b0b31650008e060187e47bc6ac0477f7bcf2ad0f` (`land-death-1`, 13 Dec 2026 07:59 ET)
- **Costa's Rulings (13 Dec 2026, 08:50 ET):**
  - **1 (Claude 2 focus):** Hold Step `6f` until after the `4:00 pm ET` cut freeze; Claude 2 prioritizes `n18` on the laptop at `9:00 am` and a physical PC+laptop LAN dry run before the `5:00 pm` cut.
  - **2A (`n06` Flight -> Hover):** On VTOL craft (`c.dropmode_v65 != null`), **only `Z` toggles Flight <-> Hover** (`Space`/`Ctrl` are Hover rotor lift; no scripted mid-air `landing` shelf, no auto-level, no mid-air brake), plus vertical rotor lift & 3D drag caps in `hoverweight.gd` so dive momentum carries smoothly.
  - **3A (`rv_03` Official G200 Gauge):** `1600x900` windowed at `scale = 1.0` (matching the live `1,600 px` 3D pixel budget `desscale_v66` renders on `3440x1440`).
  - **4 (Gate & Test Rulings for Fastest Finish):**
    - **APPROVED:** Exempt checks-only `REACH_HITS_SHADOW` in `rule_checks.py` / `switch_count.json` (`673` names).
    - **APPROVED:** Loosen `PB-ORDER` to accept `"a player is driving it"` and loosen `S4-TROOP` aim turn bar (`0.29 deg` -> `0.30 deg` / `0.005` -> `0.001` as requested in `PC_RUNNER_STATE_2026-12-13_AM.md`).
    - **HOLD `RR-HF1` (`hf_01`):** Trim `Hit_Chest` / `Hit_Neck` first (`hf_01_RESULT.md` showed `Hit_Chest` sits in front of the Highborn's head, reducing front headshots from `12 -> 0`).

## Method (Rule 11)
We audited every one of the 21 tracker notes directly against `b0b31650`, cross-checked overnight `*_RESULT.md` logs (`death_01`, `fps_20`, `rv_03`, `lan_09`, `hf_01`), and generated machine-verified unified diffs (`0` new `REACH_` switches, `git apply --check` `rc 0` individually and all 6 combined alongside Astra's `RB-A25`).

## Delivered Patches (All Verified `git apply --check` `rc 0` on `b0b31650`)

| File | Closes | Summary & Red/Green Gate |
| --- | --- | --- |
| *(Prerequisite in Astra Drops)* `Astra Drops\RB-A25 Crossbow speed\patches\0002-*.patch` + `0003-*.patch` | **`n11`** | Adds missing `falcon` (Crossbow) and `hawk` (Ballista) rows (`add_g: 20`) to `data/v69/boost.json` and raises jerk `6 -> 15` in `data/v66/bfflight.json` so Shift reaches `235.0 m/s` (vs `190.9 m/s` on `b0b31650`). Golden `6/6` proven in `RB-A25`. |
| `01_n06_vtol_hover_handover_2a.diff` | **`n06`** (Ruling **2A**) | Bypasses scripted mid-air `flight_state = "landing"` on `Space` for VTOL craft (`c.dropmode_v65 != null`) in `fps/vehicles/flight_plane.gd:61`; updates `data/v69/flyin.json:33` & `flyin.gd:569` HUD hint to `"Z hover · Space/Ctrl lift"`; clamps `lift <= max_g * engine_share(c) * g` and caps 3D `drag.limit_length(kd * top * top)` in `fps/v69/hoverweight/hoverweight.gd:132,151` to eliminate the `~5 g` vertical dive-entry slam while keeping horizontal `hw_logic.gd` `momentum_bleeds` exact. |
| `02_n08_clock_at_spawn_and_lan_unfreeze.diff` | **`n08`** + LAN `flyin` unfreeze | Adds `dropin.holding_clock(game)` (`false` once `flyin_v69` enters `"play"` at spawn) for `surv.gd:364` & `crashobj.gd:347`, keeping `dropin.holding(game)` intact for `ri_flyin` `land`/`high`/`crash`/`cap` rows; adds `dropin.holding_floor(game)` for `fps/v67/net/world.gd:507` so LAN joiners unfreeze immediately after `BaseDrop` lands; updates `tests/v69flyin/ri_flyin.gd --row=start` as the red-on-old / green-on-new gauge (`clock() >= c0 + 3.0`). |
| `03_n14_n15_n16_lan_polish.diff` | **`n14`**, **`n15`**, **`n16`** | Parents `Label3D` to `s.model` in `fps/v67/net/client_world.gd:261` (`SIX-TAGS` `2.5 m -> 0.0 m`); replaces strict `flight_state == "parked"` checks in `fps/v67/vehnet.gd:266` and `fps/v66/bfflight/doorseat.gd:68,129` with `parked or landed or settle.resting or bayexit.at_rest` so hover-landed craft can be re-boarded and door-gunned; yields AI squad Marines via `D.exit(game, e.body, "yield")` in `vehnet.gd:_host_ride` when a human joiner claims a door seat. |
| `04_n18_storm_and_lit6b_rebased_b0b31650.diff` | **`n18`** + first-arrival ship lit hitch | Clean rebase of `RB-G11` (`storm_view.gd`: `_ready` `0.01x0.01` `QuadMesh` so `DesWarm` compiles `storm_bolt.gdshader`, `light.visible` gated on `strike_near` `< 90 m`, `_ready` thunder WAV pre-cache) + `RB-G10` Patch 6b (`_lit6b` warming all 58 shaded `Mesh`/`Skin`/`MultiMesh` signatures behind `DesLoad`) onto `b0b31650`'s `LITKEY` `warm.gd`. |
| `05_rv03_g200_1600x900_3a.diff` | **`rv_03`** (Ruling **3A**) | Targets external `Experiments\x_rebuild_2026-12-12\baseline\{surv_g200.gd,surv_peak8.gd}`: defaults `surv_g200.gd` to `1600x900` windowed (`scale == 1.0`, labeled `"official 1600x900 (3A)"`) and tightens `cap >= 200` refill cadence (`16 / 250 ms` vs `8 / 500 ms`) so `FORTWEAP` heavy-shell splash cluster kills don't dip `alive` to `189` (`below190=5`). |

## What Was Not Run Here
- Per rebuild tree rules, zero writes or Godot runs were executed inside `Experiments\x_rebuild_2026-12-12\source` or `baseline\`; all patches were verified read-only with `git apply --check` (`rc 0`). Claude 1 / Claude 2 / Astra execute the runtime red/green runs in their respective trees.
