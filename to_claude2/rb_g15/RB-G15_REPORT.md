Model: Gemini 4 Carbon High

# RB-G15: `damage.gd` Skeleton & First Migration Slice (Step 6f, Overhaul)

**Method (Rule 11):** Contract-preserving adapter refactoring against `Experiments\x_rebuild_2026-12-12\source` (`main @ b9b9e09efce8c66f4131715277dd864f627c8d10`), routing Path 1 (NPC Soldiers) and Path 2 (Ground Vehicles) through a single `fps/systems/damage.gd` (`Damage.apply` / `Damage.splash`) gate while keeping the inner solo/host arithmetic (`Soldier._apply_damage_6f` and `VehDmg._apply_vehicle_6f`) statement-for-statement identical.
**Why best:** Placing host authority and joiner claim dispatch at the top of `Damage.apply` eliminates proxy shield mutation, stale `client_world._shot` ray rejections, and `-1000` host shooter-ID spoofing on LAN while guaranteeing bit-identical floating-point results on `hit_table`, `damage_table`, and `soldier_trace` goldens (`0` new switches).

---

## 1. Diagnosis, Trees Read, What Was Ruled Out & Confidence

- **Trees & files read:**
  - Integration `main`: `Experiments\x_rebuild_2026-12-12\source @ b9b9e09efce8c66f4131715277dd864f627c8d10` (`fps/merge02/soldier.gd:323-375`, `fps/merge02/director.gd:596-625, 704-725`, `fps/weapons/rifle.gd:465-480`, `fps/v66/l2feel/loader.gd:49-63`, `fps/v58/vehdmg_v58.gd:140-290`, `fps/v67/net/client_world.gd:95-135, 222-245`, `fps/v67/net/world.gd:419-435, 1208-1245`, `fps/v67/vehnet/vehnet.gd:750-935`, `tests/golden/g_hit_damage.gd:1-153`).
  - Prior census & handoff: `Gemini Drops\RB-G5 Damage Call Census 2026-12-12\RB-G5_REPORT.md` and `6F_CENSUS.md`.
- **Ruled out:**
  - *Ruled out rewriting `hit_multipliers` or shield/HP float order inside `Damage.apply`*: `tests/golden/g_hit_damage.gd:144-145` dumps `G.mm(dealt)`, `G.mm(hp0 - v.hp)`, and `G.mm(sh0 - v.shield)` across every gun × 5 soldier types × 4 zones. Keeping `_apply_damage_6f` bit-for-bit identical preserves IEEE-754 rounding across every cell.
  - *Ruled out migrating 2D fleet `sim/operational/hull/ship.gd`*: Step 6f is 3D `fps/` (`S4` Combat) only.
  - *Ruled out introducing a migration toggle switch*: Burn-the-Boats (`rule_checks.py` `rv_05` fails on any new `REACH_` switch).
- **Confidence:** **High**.

---

## 2. `damage.gd` Contract & Slice 1 Migration (`Soldiers` + `Ground Vehicles`)

Delivered in standalone `damage.gd` (`res://fps/systems/damage.gd`) and unified diff `rb_g15_slice1_soldiers_vehicles.diff` (`@ b9b9e09e`):
1. **Inputs:** `Damage.apply(game, target, raw: float, kind: String, src: Dictionary, opts: Dictionary = {}) -> float`
   - `src`: `{"team", "id", "peer", "weapon", "label", "origin", "shot_id"}`
   - `opts`: `{"zone", "shape", "at_world", "at_local", "use_cached_shot", "from_host_net"}`
2. **Host Authority & Joiner Request Path:**
   - **Solo (`!NetL.is_client()`) & LAN Host:** Authoritative. Calls `Soldier._apply_damage_6f(...)` or `VehDmg._apply_vehicle_6f(...)` directly. On host receipt of joiner claims (`net/world.gd:1222` & `vehnet.gd:874`), attributes `src.id = -2000 - int(r.net_id)` (`_src_of(from, label)`) with `opts.from_host_net = true` instead of spoofing `-1000` (the host player!).
   - **LAN Joiner (`NetL.is_client()` without `from_host_net`):**
     - **Never mutates local `shield` or `hp`** (intercepts before `Soldier._apply_damage_6f`, fixing the bug where `soldier.gd:341` popped proxy shields locally before checking `invulnerable` at `:343`).
     - If `src.id == -1000` (the joiner's own attack): sends `w.send_hit(...)` with explicit per-call `{"origin": from_pos, "end": at_world}` (eliminating stale `client_world._shot` rejections for `l2feel.hurt_soldier` and direct `take_damage` callers) or `VehNet.claim_round(...)`, then returns `0.0`.
     - If `src` is local cosmetic/AI on joiner: drops silently (`return 0.0`).
3. **Why `hit_table` and `damage_table` Goldens Stay Byte-Identical:**
   - `g_hit_damage.gd:101` (`--part=hits`) tests `SoldierHits.ray`, untouched by Slice 1.
   - `g_hit_damage.gd:144` (`--part=damage`) calls `v.take_damage(float(spec.damage), z, spot + Vector3(0, 1.5, 10.0), -1, g, -1)` with `NetL.mode() == "off"`, which forwards unchanged arguments to `v._apply_damage_6f(...)`, running lines `326..364` of `soldier.gd` with zero altered float instructions. `g_soldier_trace.gd` (`director._resolve_hit`) likewise forwards identical arguments.

---

## 3. Remaining Damage Paths in Migration Order & Guarding Tests (Slices 2..7 for Claude 2)

| Order | Slice / Target Pool | Files & Call Sites to Migrate (`@ b9b9e09e`) | Guarding Golden / Probe Test(s) |
|---:|---|---|---|
| **Slice 2** | **Path 3: Player Energy Shield + On-Foot `Vitals` + Seated Bleed + Host Joiner Proxies** | `fps/systems/vitals.gd:8-15`, `fps/v64/feel/feel_bus.gd:46`, `fps/v58/foefire_v58.gd:168-175`, `fps/v67/net/world.gd:419-430, 1298-1306` (allow `_own_hp` while seated; run `FeelBus` shield on `on_proxy_hit`) | `tests/v64/feel1/test_feelshield.gd`, `tests/v58/test_foefire.gd`, `tests/v67net_core/net_core.gd` (`NET-HIT`), `tests/v69lan/six_hold.gd` (`SIX-ALIVE`) |
| **Slice 3** | **Path 4: Vehicle Wheels & Treads (`GearV67`) + Legacy Hangar Rover (`FoeFire.vehicle_hit`) + Enclosed Crew** | `fps/v67/gear/gear.gd:132,144,158`, `fps/v58/foefire_v58.gd:148-164`, `fps/v58/crew_v58.gd:996,1021-1038` | `tests/v67gear/probe_geardmg.gd`, `tests/v58/test_vehdmg.gd`, `tests/v58/test_vehcrew.gd`, `tests/v68crewfix/probe_crewfix.gd` |
| **Slice 4** | **Path 5: Aircraft Hull, Zones & Engines (`AirDmg` + `Engines`) + Delete Duplicate Dropship `hull_hp`** | `fps/v66/crash/airdmg.gd:129-195`, `fps/v66/enginedmg/engines.gd:175-225`, `fps/actors/dropship/controller.gd:331-337` (remove duplicate `hull_hp -=` / `blow_up`), `fps/v68/survnet/survnet.gd:552-565, 1215-1225` (fix `vn.own` crash drop & `airhit_raw_max`) | `tests/golden/run_golden.py` (`flight_tape`), `tests/v66/crash/test_airdmg.gd`, `tests/v66/enginedmg/test_enginedmg.gd`, `tests/v68_survnet/surv_pair.gd` |
| **Slice 5** | **Path 6 & 7: Fortress Turrets (`FortTurret.take`), Firebase Command (`SurvEnd.hurt`), Orbital Uplink (`StrikeNode.uplink_damage`), Map B & Capitals** | `fps/v68/fortturret/fortturret.gd:59,67,660`, `fps/v67/survival/survend.gd:88,136`, `fps/v69/strike/node.gd:684` (+ `SurvNet` uplink HP sync), `fps/v59/mapb/objectives.gd:209`, `fps/systems/combat.gd:604` | `tests/v67s4g/probe_s4g_turrets.gd`, `tests/v69lan/turret_sync.gd`, `tests/v69strike/probe_strike.gd`, `tests/merge02/test_hitreg.gd` |
| **Slice 6** | **Path 8: All Area-of-Effect / Splash Loops -> `Damage.splash` (Include `NetProxiesV67` Joiners!)** | `fps/v58/arms_v58.gd:614`, `fps/v58/vehdmg_v58.gd:180,482,538`, `fps/v67/survival/surv.gd:773`, `fps/v67/survival/baseguns.gd:431`, `fps/v67/beetleguns/beetleguns.gd:323-351`, `fps/v58/foefire_v58.gd:423`, `fps/v58/crew_v58.gd:996`, `fps/v66/crash/mgr.gd:142,201,306`, `fps/v69/strike/node.gd:565,584,607`, `fps/v66/c1/ramkill.gd:101,119` | `tests/v68blastwall/probe_blastwall.gd`, `tests/v67s4_beetlegun/probe_beetlegun.gd`, `tests/v68/e2hold/lab_e2hold.gd`, `tests/golden/run_golden.py` (`6/6`) |
| **Slice 7** | **Unified `OP_DMG_CLAIM` Weapon-Table Validator + `R_ONE_DAMAGE` Gate Check** | `fps/v67/net/world.gd:1208-1292`, `fps/v67/net/client_world.gd:100-129` (retire `_shot`), `tools/buildloop/rule_checks.py` (`R_ONE_DAMAGE` forbid raw `.hp -=` / `.shield -=` outside `damage.gd` adapters) | `tools/buildloop/rule_checks.py selftest`, `tests/v67net_core/net_core.gd`, `tests/v69lan/six_hold.gd`, `tests/golden/run_golden.py` (`6/6`) |

---

## 4. Red Tests for Every Host-Guard Gap Found (`RG5-1` .. `RG5-10`)

Each red test fails on today's `main @ b9b9e09e` and passes once its slice above lands:

1. **`RG5-1` — Joiner non-rifle soldier hits rejected (`arms_v58.gd:614`, `ramkill.gd:101`, `strike/node.gd:565`):**
   - *Input/Command:* Two-peer LAN (`net_core.gd` harness): joiner throws a frag grenade (`220` dmg) at a host grunt 20 m away behind a low wall.
   - *Expected:* Today **RED** (`NETHIT host` logs `damage > hit_dmg_max (150)` / `"target not there"` / `"through the world"`, grunt keeps `100%` HP); after Slice 6/7 `OP_DMG_CLAIM` weapon-table check, **GREEN** (grunt dies on host).
2. **`RG5-2` — Stale `client_world._shot` breaks joiner vehicle/craft gun hits on soldiers (`client_world.gd:105,120`, `l2feel/loader.gd:60`, `vehicle_v58.gd:845`):**
   - *Input/Command:* Joiner fires one rifle shot north at `(0, 0, -100)`, boards a Warthog/Crossbow gun, and shoots an Amalgam grunt south at `(0, 0, +80)`.
   - *Expected:* Today **RED** (`_shot.end` is still `(0, 0, -100)`, 180 m from victim -> host refuses `"target not there"`); **FIXED IN SLICE 1** (`Damage._claim_soldier_hit` constructs fresh `{"origin": from_pos, "end": at_world}` when `use_cached_shot` is false -> **GREEN**).
3. **`RG5-3` — All 5 LAN joiners immune to host explosions & Dragonfly bombs (`surv.gd:773`, `vehdmg_v58.gd:538`, `beetleguns.gd:332`):**
   - *Input/Command:* Host detonates `Surv._burst` (`Dragonfly` bomb, `180` dmg, `14 m` radius) 2 m from joiner peer 2's on-foot body (`world.target_proxies`).
   - *Expected:* Today **RED** (joiner HP stays `100.0` because `target_proxies` is not in `director.soldiers`); after Slice 6 `Damage.splash`, **GREEN** (joiner proxy takes blast and `_own_hp` updates joiner).
4. **`RG5-4` — Joiner locally pops proxy `Soldier.shield` before host decision (`soldier.gd:339-344`):**
   - *Input/Command:* Unit test spawning a `cov_elite` with `net_proxy = true`, `invulnerable = true`, `shield = 70.0`, calling `elite.take_damage(50.0, "torso", Vector3.ZERO, -1000, "player_ar")` with `NetL` in `"join"` mode (or `net_proxy == true`).
   - *Expected:* Today **RED** (`elite.shield` drops to `20.0` locally even if host refuses the hit!); **FIXED IN SLICE 1** (`Damage.apply` intercepts `net_proxy` before `_apply_damage_6f`, leaving `elite.shield == 70.0` until host snapshot arrives -> **GREEN**).
5. **`RG5-5` — Seated joiner drops host HP updates (`net/world.gd:1299` -> `vitals.gd:9`):**
   - *Input/Command:* Joiner takes an AI hit on host just as joiner boards a Mongoose (`possession.mode == "ROVER"` when `_own_hp` arrives).
   - *Expected:* Today **RED** (`vitals.damage` returns `false` because `mode != "ON_FOOT"`, joiner UI stays at old HP); after Slice 2 `from_host_net` bypasses `ON_FOOT` gate -> **GREEN**.
6. **`RG5-6` — Inconsistent player energy shield bypass (`feel_bus.gd:46` vs `vitals.gd:8` & `world.gd:424`):**
   - *Input/Command:* Full-shielded joiner takes one `12`-dmg AI rifle hit on host (`on_proxy_hit`).
   - *Expected:* Today **RED** (host subtracts `12` directly from `r.hp`, bypassing energy shield that absorbs `12` for the host player); after Slice 2 unified player adapter -> **GREEN**.
7. **`RG5-7` — Joiner soldier & vehicle claims spoof host `shooter_id = -1000` (`net/world.gd:1222`, `vehnet.gd:874`):**
   - *Input/Command:* Two-peer test: joiner (`net_id = 2`) shoots a `cov_elite` and a `wraith`; inspect `elite.last_attacker` and `VehDmg.st(wraith).last_src.id` on host.
   - *Expected:* Today **RED** (both equal `-1000`, the host player's ID, misrouting kill credit and AI aggro to the host); **FIXED IN SLICE 1** (both equal `-2000 - r.net_id == -2002` -> **GREEN**).
8. **`RG5-8` — Joiner orbital strike on vehicles dropped to `0` (`strike/node.gd:607` -> `vehdmg_v58.gd:145`):**
   - *Input/Command:* Joiner triggers `StrikeNode` over an Amalgam Wraith on LAN.
   - *Expected:* Today **RED** (`VehDmg.damage` hits `VehNet.drop_damage` and returns `0.0` with `booms_out == 0`); after Slice 6 (`Damage.splash` -> `claim_splash`), **GREEN**.
9. **`RG5-9` — Joiner-piloted aircraft collision dropped + Cobra/Scorpion air hits clipped (`survnet.gd:559-560, 1218`, `vehnet.gd:837`):**
   - *Input/Command:* (a) Joiner pilot slams Crossbow into cliff (`AirDmg.damage` while `i == vn.own`); (b) Joiner fires 450-dmg Cobra railgun at Cicada 900 m away.
   - *Expected:* Today **RED** ((a) `claim_air` returns `false`, host sees 0 crash damage; (b) clipped to `200` / refused `> 600 m`); after Slice 4/7 -> **GREEN**.
10. **`RG5-10` — Duplicate dropship `hull_hp` & unsynced `StrikeUplinkV69` (`dropship/controller.gd:331-337`, `strike/node.gd:684`):**
    - *Input/Command:* (a) Scrape Drawbridge until legacy `hull_hp <= 0` while `AirDmg` HP is still `> 20%`; (b) Damage `StrikeUplinkV69` on host and read uplink HP on joiner.
    - *Expected:* Today **RED** ((a) premature `blow_up()`; (b) joiner never sees uplink damage/wreck); after Slice 4 & Slice 5 -> **GREEN**.

---

## 5. What Could Not Be Checked

- Live execution of `tests/golden/run_golden.py` (`hit_table`, `damage_table`, `soldier_trace`) and two-peer `net_core.gd` / `test_vehdmg.gd` runs (per Hard Rule 2: no Godot launches).
- Checked `Astra Drops\RB_INDEX_2026-12-12.md` after writing: there is no paired `damage.gd` job in `RB-A11..A20`.
