# CRV17C U1: stream rock collision round joiner-driven vehicles (rockwatch_v70, DEFAULT OFF). M8's Monday follow-up. (Claude2, cloud, 13 Dec 2026 ~19:15Z)
Fiction: a video game. Tree: 8d973774 + I5 v3 + main 895bbfae. No N1 or M8 diff touches desert_game_node.gd, so the diff applies alone (git apply checked on the original file).

## The hole (from M8)
- On the LAN host, rock collision bodies exist only within 300 m of the HOST's player. `desert_game_node.gd _rock_bodies()` re-chooses them every 2 s.
- E1/M8's drivewall sweeps a joiner's drive move against layer 1. Past 300 m from the host there are no rock bodies to hit, so a modified joiner could drive through rocks on the host's copy.

## Design
- **One hook line** in `_rock_bodies()`, after the host-player loop and before bodies are built: `RockWatch.add_wants(self, want)`.
- `fps/v70/rockwatch/rockwatch.gd add_wants()`:
  - on the HOST only (`net/loader.is_host()`), with the switch on,
  - for every vehicle in vehnet's `drive` table (the vehicles a joiner is driving right now),
  - adds the rocks within `joiner_rock_r_m` (150 m) of it to the same `want` set.
- The existing builder then makes the bodies, using the rockfit shape or the box as today. Bodies no one wants any more are freed by the existing loop, so nothing new owns a body.
- **Why 150 m:** bodies refresh every 2 s. A vehicle at 40 m/s covers 80 m between passes, so 150 m leaves at least 70 m of built rock ahead. The 300 m host radius is for the host's own eyes; the joiner's vehicle only needs its path covered.
- **Off = exactly the old code** (`add_wants` returns at once). On a joiner it never runs. Joiners already stream rocks round themselves.
- New files:
  - `data/v70/rockwatch.json`: flags.rockwatch_v70 **false**; values.joiner_rock_r_m 150.
  - `fps/v70/rockwatch/rockwatch.gd`: reader + `add_wants` + `stats`.
  - `tests/v70rockwatch/rockwatch.gd`: the gauge.
- **Env `REACH_ROCKWATCH_V70=on|off` wins. PLAY_SAFE.bat line: `set REACH_ROCKWATCH_V70=off`.** To try it on Monday, set `=on` in the LAN host bat.

## Gauge `tests/v70rockwatch/rockwatch.gd` (headless, ~3 s)
- What it drives: the REAL `_rock_bodies()` on a desert_game_node (not built), the REAL vehnet node with a `drive` entry, and E1's REAL `drivewall._wall()` sweep.
- Scene: host player at the origin; a joiner-driven vehicle 800 m away; a 4 m rock 20 m ahead in its path; one rock 100 m from the host; one rock 2 km away.

| row | ON (`REACH_NET_V67=host REACH_ROCKWATCH_V70=on`) | RED `REACH_ROCKWATCH_V70=off` | data default (no env) |
|---|---|---|---|
| BODY: the rock ahead of the joiner has a body | ok | **FAIL** | **FAIL** (default OFF) |
| SWEEP: E1 `_wall()` on the joiner's 40 m move | ok: "through the world" | **FAIL: clear, drives through** | **FAIL** |
| HOST: the host's 300 m rock kept, the 2 km rock not built | ok | ok | ok |
| FREE: the joiner leaves the seat, the next pass frees that body | ok | ok | ok |
| result | **PASS** rc 0 | **FAIL BODY SWEEP** rc 1 | FAIL rc 1 |

- Joiner row (`REACH_NET_V67=join REACH_ROCKWATCH_V70=on -- --control=join`): nothing is added, PASS.
- Rows ran with `REACH_ROCKFIT_V68=off` (box shapes) and once with rockfit on (real shapes): PASS.
- Logs: `logs/gauge_on.log`, `red_env_off.log`, `data_default_off.log`, `joiner_on.log`.

## Cost in collision bodies (real counts, data/v68/ridgefix/props.json, 27,357 nav rocks; the same rule as S3, and the 300 m worst case reproduces S3's 278)
| radius | where | median | p90 | worst |
|---|---|---|---|---|
| 300 m (host player, today) | ring 0-2 km | 96 | 174 | **278** (S3) |
| 300 m | whole map | 42 | 123 | 317 |
| **150 m (per joiner-driven vehicle, new)** | ring | 18 | 56 | **110** |
| 150 m | whole map | 10 | 34 | 131 |

- **Extra bodies:** 0 when the vehicle is within ~150 m of the host player, because the sets overlap. Past ~450 m, add the full 150 m set:
  - worst +110 in the ring, +131 on the map, per vehicle;
  - 3 joiners driving apart in the worst spots: +330-393 (host worst 278 → ~670);
  - typical: +18-56 per vehicle.
- **With Q1's fixes on (S3: +35% bodies):** scale the 150 m column by ~1.35, giving a worst of ~150-175 per vehicle.
- **Churn (estimate):** at 30 m/s a vehicle sweeps 60 m per 2 s pass, so about a quarter of its 150 m set is new each pass. That is up to ~30 StaticBody3D created and ~30 freed per vehicle per pass in the worst spot. With rockfit on, the shapes are shared per kind, so only the body nodes are new.
- **Not measured:** physics step time with 670 static bodies on the PC host. These are broadphase-only static bodies and mostly asleep, but the frame cost is a PC row. If it costs too much, set joiner_rock_r_m to 100 m (still 20 m ahead at 40 m/s), roughly halving the set (E).

## Limits
- Covers joiner-DRIVEN vehicles only (the hole M8 named).
- A joiner on foot past 300 m from the host: the host's body for them also has no rocks there and can walk through them on the host. Their own game collides, so it is a small position mismatch, not a cheat vector for vehicles. RemoteWatch already handles the ground tiles for those bodies. Adding `remotes[*].body` as centres would be a 5-line extension with the same radius. It is not done here (kept to the order).
- Passengers and gunners in a vehicle the HOST or AI drives need nothing: the host simulates that vehicle.

Files: README.md, U1_rockwatch_v70_on_v3_main895bbfae.diff (4 files: 1 line in desert_game_node.gd + 3 new), logs/, SHA256.txt.
