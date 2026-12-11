# AIRBAL v1 (switch `airbal_v68`, OFF) on V68 fold2. 10 Dec 2026. Fiction: a video game.

## What it does
This is the first-pass air balance for the six MAD craft: Lance (actor `sabre`), Falcon, Hawk, Longsword, Drawbridge (actor `pelican`) and Vulture. While the switch is ON:
- **Hulls are tougher.** The hit-point pool starts at the new table value. The disabled line is a share of the pool's max, so it moves up with it.
- **Engines are tougher.** Each engine of these craft starts at the new hp, whether its engines come from the ENGDMG row (Drawbridge) or the F1 auto row (one engine per thrust socket).
- **Collisions hurt less.** A `"collision"` class hit takes `collision_x` of what it took before. Small craft x0.75, medium x0.6, large x0.45. Today no crash row has a `"collision"` key, so the old factor was 1.0.
- **Crashes blow up at a higher speed.** A craft with a row blows up at 160 m/s closing speed instead of 120. The damage slope in `v58_crash_tick` runs from 40 to 160 instead of 40 to 120.
- **An engine panel no longer disables the craft at once.** This applies only to a craft that has ENGDMG engine pools. A hit on an `engine_*` / `fan_*` hull panel goes to the nearest engine on that side, exactly as a hit on that engine's own `eng66:<id>` box would. The engine takes the full hit and the hull takes `engine_hull_x` of it. Before, it disabled a craft in state "ok" on the spot.
  - With no engine to give the hit to, it is a plain hull hit.
  - A craft with no engine pools (enginedmg off, or no row and no sockets) keeps the V66 rule.

A craft with no row is untouched. Banshee, Space Banshee, Seraph, Gigas and Lich have only a `collision_x` row: their hull and engine hp do not change, and the 160 m/s blow-up applies to them too.

With the switch OFF every hook is a pass-through, and the game behaves exactly as before. That was checked by running the existing gauges, see Results.

Switch: `data/v68/airbal.json` `flags.airbal_v68` (false). The env var `REACH_AIRBAL_V68=on|off` wins over the file.
Red controls (switch ON): `REACH_AIRBAL_CONTROL=` one of these:
- `nohull`: hull_hp and engine_hp are ignored
- `nopanel`: the V66 panel rule is back
- `nobump`: collision_x and the 160 m/s blow-up are ignored

**The numbers are first-pass guesses for Costa to tune.** They are all in `data/v68/airbal.json`.

## Table (old = V68 fold2 data, new = ON)
| craft (actor id) | hull hp old -> new | engine hp each old -> new | collision x old -> new | blow-up m/s old -> new |
|---|---|---|---|---|
| Lance (`sabre`) | 420 -> 800 | 220 (auto) -> 400 | 1.0 -> 0.75 | 120 -> 160 |
| Falcon (`falcon`) | 500 -> 1000 | 220 (auto, if it has sockets) -> 400 | 1.0 -> 0.75 | 120 -> 160 |
| Hawk (`hawk`) | 550 -> 1100 | 220 (auto, if it has sockets) -> 400 | 1.0 -> 0.75 | 120 -> 160 |
| Longsword (`longsword`) | 1200 -> 2000 | 220 (auto) -> 500 | 1.0 -> 0.6 | 120 -> 160 |
| Drawbridge (`pelican`) | 1400 -> 2400 | 280 (enginedmg.json) -> 500 | 1.0 -> 0.6 | 120 -> 160 |
| Vulture (`vulture`) | 2200 -> 3600 | 220 (auto, if it has sockets) -> 600 | 1.0 -> 0.45 | 120 -> 160 |
| Banshee, Space Banshee, Seraph | unchanged | unchanged | 1.0 -> 0.75 | 120 -> 160 |
| Gigas | unchanged | unchanged | 1.0 -> 0.6 | 120 -> 160 |
| Lich | unchanged | unchanged | 1.0 -> 0.45 | 120 -> 160 |
| anything else (phantom, spirit, ...) | unchanged | unchanged | unchanged | unchanged (120) |

Old values come from these files:
- hull: `data/v66/crash.json` values.craft.<id>.hp
- engine: `data/v66/enginedmg.json` craft.pelican engines[].hp; `data/v67/flightdmg.json` values.auto.hp_per_engine
- blow-up: `data/v58/craft.json` craft.blowup_above_mps

The Lance's actor id is `sabre` in `data/v66/lance.json` (guns.actor_id) and in `fps/v66/lance/bind.gd`.

The Survival Cicada still gets its own hp. `fps/v67/survdrop/survdrop.gd` ~219-227 sets pool.hp and pool.max after `AirDmg.st()` has made the pool, so it overrides the airbal value.

## Files
- `files/fps/v68/airbal/airbal.gd`: the loader. It provides `on()`, `control()`, `hull_hp`, `engine_hp`, `bump_x`, `blowup_above`, `panel_spared`, `panel_zone` and `pick_engine`. It reads the env on every call (the hovertrim way), so a pool made lazily later still reads the switch.
- `files/data/v68/airbal.json`: `_doc`, `flags`, `values` (blowup_above_mps 160, engine_panel_disable false), `craft` rows.
- `files/tests/v68airbal/airbal.gd`: the headless gauge.
- `tools/patch_airbal_v68.py`: the patcher. sha256 `8a640b472a15c141dd499f4faa881c469e1f2d8508fbdb1fbdb1d8f1446d7c46`. The other files' sha256 are in `results/SHA256.txt`.

## Hooks: 8 lines in 3 files, each tagged `# V68 AIRBAL (airbal_v68)`
Each anchor must match one whole line exactly once. Line numbers are after the patch.
| file:line | added line | anchor |
|---|---|---|
| fps/v66/crash/airdmg.gd:14 | `const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")` | after `const L := preload("res://fps/v66/crash/loader.gd")` |
| fps/v66/crash/airdmg.gd:44 | `hp0 = AirbalV68.hull_hp(aid(c), hp0)` | after `var hp0 := float(row(c).get("hp", 800))` in `st()` |
| fps/v66/crash/airdmg.gd:153 | `take *= AirbalV68.bump_x(aid(c), cls)` | after `var take: float = raw * float(r.get(cls, 1.0))` in `_damage` |
| fps/v66/crash/airdmg.gd:154 | `zone = AirbalV68.panel_zone(c, zone, at_local)` | before the ENGDMG `take = load(...engines.gd").on_hit(...)` line |
| fps/v66/crash/airdmg.gd:180 | `engine = engine and not AirbalV68.panel_spared(c)` | after `var engine := zone.begins_with("engine") or zone.begins_with("fan")` |
| fps/actors/dropship/controller.gd:13 | `const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")` | after the `const BFFlightV66 := preload(...)` line |
| fps/actors/dropship/controller.gd:317 | `above = AirbalV68.blowup_above(actor_id, above)` | after `var above := float(V58.value("craft","blowup_above_mps",120.0))` in `v58_crash_tick` |
| fps/v66/enginedmg/engines.gd:89 | `load("res://fps/v68/airbal/airbal.gd").engine_hp(String(c.get("actor_id")), engines)` | before `cg /= maxf(total, 0.0001)` in `attach()` |

`engines.gd` uses `load()`, not a const, because it already preloads airdmg.gd, which preloads airbal.gd. airbal.gd load()s engines.gd only when a hit lands, so there is no preload cycle. MOTH_V68e hovertrim's two anchors in engines.gd still match once with AIRBAL applied (checked), and the two packages can go in either order.

## Apply / check / revert
```
python -I tools/patch_airbal_v68.py <source_dir> --check    # 8 anchors, each must match exactly once; the 3 new files must not exist yet. Writes nothing.
python -I tools/patch_airbal_v68.py <source_dir>            # adds the 8 lines and copies files/ (a second run says "already applied")
python -I tools/patch_airbal_v68.py <source_dir> --revert   # removes the 8 lines and deletes the 3 copied files (and the empty dirs it made)
```
CRLF files stay CRLF. `apply` then `--revert` gives a tree identical byte for byte to the one before (`diff -r` clean, checked).

## Play bats
Add this line next to the other `set "REACH_..."` lines (for example V68_PLAY.bat / PLAY_DESERT.bat):
```
set "REACH_AIRBAL_V68=on"
```
Leave it out, or set it to `off`, for the shipped behaviour.

## Rows for the PC
| row | command (from the source dir) | want |
|---|---|---|
| airbal gauge | `godot --headless --path . -s res://tests/v68airbal/airbal.gd` | `AIRBAL RESULT PASS 38/38` |
| red nohull | same, env `REACH_AIRBAL_CONTROL=nohull` | `AIRBAL RESULT FAIL` (hull_*, enghp_* FAIL) |
| red nopanel | same, env `REACH_AIRBAL_CONTROL=nopanel` | `AIRBAL RESULT FAIL` (panel_* FAIL) |
| red nobump | same, env `REACH_AIRBAL_CONTROL=nobump` | `AIRBAL RESULT FAIL` (bump_*, blowup_*, crashtick_* FAIL) |
| switch off, same as before | test_crash.gd and test_enginedmg.gd arms with REACH_AIRBAL_V68 unset, before and after the patch | the same verdict lines |
| feel | V68 desert play with `REACH_AIRBAL_V68=on`: shoot a Drawbridge's and a Lance's engine pods and fly into terrain at 130-150 m/s | engine pod hits wear that engine and do not disable at once; a 140 m/s hit is hull damage, not a blow-up |

The gauge sets REACH_AIRBAL_V68 itself (ON and OFF for each check). It forces airdmg_v66, enginedmg_v66 and flightdmg_v67 on, as the V68 data already has them.

## Results (cloud, 10 Dec; text-only V68 fold2 tree + a minimal project.godot + an import pass, Godot 4.7.2 headless; no art, no reach_soldier .so)
Logs are in `results/`.
- `--check` on a fresh copy: `AIRBAL PATCH: all 8 anchors match exactly once; 3 new files are free`. Apply, then `--revert`: `diff -r` against the original is clean.
- `--check-only` parse of airdmg.gd, controller.gd, engines.gd, airbal.gd and the gauge: rc=0 for all five. A planted syntax error gives rc=1, so the check is real.
- Gauge ON: `AIRBAL RESULT PASS 38/38`. Reds: nohull `FAIL 26/38`, nopanel `FAIL 32/38`, nobump `FAIL 20/38`. The gauge printed 0 SCRIPT ERRORs in all four runs.
- **Switch-off identity:** I ran the existing gauges in the unpatched and the patched tree with REACH_AIRBAL_V68 unset: tests/v66/crash/test_crash.gd arms rule, pool, stick, flare and off, and tests/v66/enginedmg/test_enginedmg.gd arms zones, pool, hover, repair, flight, same and off.
  - All 12 logs are identical once script line numbers are normalised. That is 0 differing lines out of about 419k, including the 399k-line flare log.
  - Same verdicts both ways. CRASH flare, stick and off FAIL in this art-less tree before the patch too.
- With the switch ON, the existing ENGDMG and CRASH arms keep their verdicts. ENGDMG-POOL reads "WING L 470 of 500" instead of "250 of 280".

## Not done / open
- **No desert map run.** This tree has no art and no .godot import of the real assets. The gauge uses stand-in craft for the hull, panel, bump and engine checks. For the crash-tick check it uses the game's own controller off the tree, with only `support_count()` stubbed.
- **Engine rows.** In this tree Falcon, Hawk and Vulture get no engine row: no ENGDMG row, and no thrust sockets for the F1 auto row (craftw1 packages are not in it). Their panel and engine-hp lines use a two-engine fixture row and say "(fixture engine row)". In the full game, if they have no sockets, the panel rule stays V66 for them (no pools), and engine_hp has nothing to change.
- **Disabled craft.** The panel mapping also applies to a craft that is already disabled. Such a hit then wears that engine and takes only `engine_hull_x` off the hull, as a hit on the engine's box does today. The V66 `hulldmg.engine_out` visual for an engine panel hit on a disabled craft no longer fires for spared craft.
- The 160 m/s blow-up applies per craft (rows only) rather than globally, so phantom and spirit keep 120.

## v1.1 (review, 10 Dec)
- panel_zone only remaps a panel hit while the craft is in state ok; an already-disabled craft keeps the V66 engine_out tear-off. Gauge rerun: ON PASS 38/38, nopanel FAIL 32/38.
- PC must confirm on the full tree that falcon, hawk and vulture really get ENGDMG engine pools (flightdmg auto rows by thrust socket); the cloud gauge used a fixture row for them. Without pools the old panel rule stays for that craft.
