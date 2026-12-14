# RED R2: c2-n1 (Network v1 squads + hits) and c2-nfix (LAN smoke-test fixes). Claude2 cloud, 14 Dec 2026 ~12:30Z. Fiction: a video game.
Tree: main **cb14c736** (/root/w/main, d23de759), copied to /root/w/r2 for the runs. PC main 3b73c817 is not in the cloud, so everything below is checked against cb14c736. No code was changed and nothing was committed or pushed.
Cloud stand-ins in /root/w/r2 only (never shipped): `tools/merge02/make_ph_assets.py` placeholder soldier bodies, copied over the 5 missing Astra candidate GLBs (`assets/candidates/astra/d06_t3/cov_{grunt,elite,jackal}.glb`, `n06_r4_a7/unsc_{marine_i5,odst_i8}.glb`). Without them `director.spawn` returns null ("S1: placeholder body ... missing"), 0 grunts are made, and the gauge proves nothing.

## Verdicts
| item | verdict | why (short) |
|---|---|---|
| c2-n1 Network v1 squads+hits | **CLOSED-already-landed** | Squad orders (22/23), shots (26/38) and joiner hits (27) with the host re-check are on cb14c736. The NET_CORE pair passes SHOT, MAP, REFUSE, HIT and REJOIN today, and the trusthit and nofwd reds fail as they should. |
| c2-nfix smoke-test fixes | **CLOSED-already-landed** | NETFIX, NETFIX2 and NETFIX3 (6 Dec) plus frozenfix_v70 (A4) are on cb14c736. In the 12 Dec PC+laptop smoke, JOIN, link and the vehicle table passed. The turret-count line was a start-up order race, not a lasting fault. The remaining eye checks belong to R7 c2-reh (PC + laptop). |

## c2-n1: evidence
**Code on cb14c736 (read):**
- `fps/v67/net/session.gd:13` `const PROTO := 2` ("+ 26 SHOT, 27 HIT"). The wire proto is `vehnet.proto(PROTO) + REBUILD_STEP` (6). An old build is refused with the build message, and gauge NET-PROTO covers that (not re-run here).
- `fps/v67/net/world.gd`: T_ORDER 22 / T_ORDER_ACK 23 (`_apply_order` -> `squad_v58.give(..., "net:<who>")`, plus the LANVEH `#` vehicle orders), T_SHOT 26 (h->c, reliable ch 2, sent once), T_SHOTS 38 (one batched NPC-shot packet per tick, under 1200 B), T_HIT 27 (c->h). `_hit_check` refuses a claim for no such soldier, already dead, friendly, rate (`hit_rate_max` 24/s), damage (`hit_dmg_max` 150), range (400 m), "not from the body" or "target not there" (`hit_tol_m` 1.0 against the host's own snapshot record, HITFILL tall-body top), or a world ray in between.
- Joiner doors: `fps/v58/squad_v58.gd:186` give() -> `boot.forward_order` (the tac map's squad orders go through give(); vehicle orders go through LANVEH in `fps/v66/desert/tacorders.gd`). `client_world.emit` / `player_hit` -> `world.send_hit`.
- The AI targets joiners: `fps/merge02/director.gd:476` `NetBootV67.net_enemies(team)` and `:505` `net_target(tid <= -2000)`.
- Rejoin: `held` by name, `grace_s` 30, plus heldtoken_v70 / tokenkick_v70 (data/v70, default true).
- Wire table (OPCLASH, measured, `logs/opclash_table.txt`): 34 wire ids with no clash, including 22 T_ORDER, 23 T_ORDER_ACK, 26 T_SHOT, 27 T_HIT and 38 T_SHOTS. The OPCLASH gauge's own reds (dupwire, dupop, reuse, route, literal) all FAIL as planted, so the gauge reads PASS.

**Switches:** network play is the mode switch `REACH_NET_V67=host|join|off` (data/v67/net.json `net_v67: false` = single player unless the LAN bats set it, as J-125 designed). There is no new V70 fix switch here, so no PLAY_SAFE line is owed for this item. The v70 net switches built on it (heldtoken, tokenkick, ctlrole, remotewatch, frozenfix, respawnsync, seatbool) are all default true in data/v70/*.json on cb14c736. Note: no PLAY_SAFE.bat is tracked in cb14c736 (only `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat`). The PLAY_SAFE lines live in the sync stacks (e.g. G17STACK).

**Gauge (measured today, cb14c736 + stand-in bodies):** `tests/v67net_core/net_core.gd` is a real two-process ENet pair on 127.0.0.1, run by `core_pair.sh` (in this folder; default row v66_desert_play_medium, same as the "hangar" row today, since both load the desert). Logs are the NET- lines in `logs/`.

| run | env | SHOT (join) | TARGET h/j | HIT (host) | MAP h/j | REFUSE | REJOIN | PAUSE h/j |
|---|---|---|---|---|---|---|---|---|
| ph2 | defaults | 273/273 PASS | PASS/PASS | **FAIL** 0 applied, 9 "not from the body" | PASS/PASS | PASS | **FAIL** 11.2 m | FAIL/PASS |
| rep3 | defaults | 311/311 PASS | PASS/PASS | PASS (4 applied) | PASS/PASS | PASS | PASS 0.000 m | FAIL/PASS |
| dbg* | defaults | PASS | PASS/PASS | PASS (7 applied) | PASS/PASS | PASS | PASS | FAIL/PASS |
| noflyin | FLYIN_V69, DROPIN_V67, BASEDROP_V67 off | 59/59 PASS | **FAIL/FAIL** | PASS 8/8, 0 refused | PASS/PASS | PASS | PASS 0.003 m | PASS/PASS |
| noflyin2 | same, pristine world.gd | 51/51 PASS | **FAIL/FAIL** | PASS 8/8 | PASS/PASS | PASS | PASS 0.002 m | PASS/PASS |
| red trusthit | REACH_NET_CONTROL=trusthit | PASS | PASS | **FAIL** (planted 20 m-off claim applied): red bites | PASS | PASS | PASS | FAIL/PASS |
| red nofwd | REACH_NET_CONTROL=nofwd | PASS | PASS | PASS | **FAIL/FAIL** ("no MOVE order arrived"): red bites | **FAIL**: red bites | PASS | FAIL/PASS |

\* dbg had one diagnostic print added to world.gd's "not from the body" branch. It was reverted before noflyin2.

How to read the FAILs (diagnosed, part measured):
- **Host PAUSE FAIL and the default-env HIT/REJOIN misses come from the gauge's set-up, not the net code.** On today's main the host opens with FLYIN_V69 (the player flies the Drawbridge in). The host body moved 1204-1270 m in the 5 s pause (measured), so it is in flight. Meanwhile the joiner's body on the host stays NETFIX2-frozen ("held still, inputs dropped" until the drop-in ends and a floor ray hits). The joiner walks 11 m on its own screen, and its rifle claims come from (2.5, -48.25, -7.29) while the host's copy stands at (0, -49.96, 4.0) (measured, dbg/rep3). So the claims are refused "not from the body", as designed. With fly-in and drop-in off, HIT is 8/8 applied with 0 refused, and REJOIN and host PAUSE pass (measured, 2 runs).
- **TARGET FAIL in the noflyin arm** is not explained. The patrol is set at (39, 72), next to the joiner at (32, 67), and grunts aimed at the proxy 8 times and 0 times, with 0 rounds landing. Guess: cloud stand-in base geometry blocks the grunts' sight at that start spot. TARGET passed in all 4 default-env runs (6-22 AI rounds on the joiner's body, its hp falls on the joiner).

**What is left (none of it is c2-n1 core; each is already owned elsewhere):**
1. Joiner grenade and tank-shell kills credited only partly ("not from the body" / "target not there"): 6f-7, the Monday stack (L8/FF3), not on cb14c736.
2. Kill feed and points to the joiner (killcredit, killfeednet): not on cb14c736. Costa ruled 14 Dec 11:49Z "kill credit ON". Owned by R7 c2-reh (needs 3b73c817 + killcredit).
3. Gauge upkeep (test code, not done here, no commit allowed): `net_core.gd`'s default and hangar rows now both run the desert with the host's fly-in. Run it with `REACH_FLYIN_V69=off REACH_DROPIN_V67=off REACH_BASEDROP_V67=off`, or have the gauge set these.
4. Observation for Claude1 (not fixed; it needs a ruling, not an immunity-style patch): while the host's body for a joiner is NETFIX2-frozen, the host acks no inputs. The joiner then gets no reconcile and can walk away from its host copy (11 m in the gauge). It snaps back once the host unfreezes it. Hit claims made in that window are refused.

## c2-nfix: evidence
**On cb14c736 (read):**
- NETFIX (6 Dec): `fps/systems/demo.gd:640` ON_FOOT `holds_own_body` (the joiner's own body is not ticked before the host's first snapshot places it). `fps/v67/dropin/dropin.gd:73` (a joiner plays no drop-in of its own). `fps/v67/net/world.gd:395-402` (a joiner who arrives mid drop-in goes to where play starts, with one floor ray).
- NETFIX2: `world.gd:410` (`"frozen": true`) and `:545-565` (frozen until the drop-in ends and a floor ray hits). `tests/v67net/net_thin_join.gd:36` wall-clock watchdog.
- NETFIX3: `tests/v67net/net_row.gd:133-165` NETSPAWN / floor gates, judged after release.
- frozenfix_v70 (CRV17C A4, default true in `data/v70/frozenfix.json`, env `REACH_FROZENFIX_V70=off`; gauge `tests/v70frozenfix/frozenfix.gd` with an off-red): `world.gd:555`.
- LAN15C review follow-ups present: A1 `vehnet.gd:197 func remote_seated` exists. A3 `_join_tick` now uses `str(pos.mode)` (`vehnet.gd:1017-1019`), not `String(...)`. A2 craft claims go through seatbool_v70 `_boardable` (default true).

**Smoke results (from the record, not re-run by me):** in the 12 Dec PC-host + laptop-joiner LAN smoke, JOIN, link and the vehicle table passed. 13 Dec LAN rehearsal (cloud, real ENet, host + 2 joiners, G17STACK): rifle, craft claims 20/20, own-strike death, rejoin and n20 respawn all PASS (`to_claude1/CRV17C/LANREHEARSAL/README.md`). J-20261214-44 then marked 8 rows settled. Measured today on cb14c736: NET-STALL load/start/play PASS in every pair, and REJOIN PASS (0.000-0.003 m) whenever the body is not fly-in-frozen.

**Turret-count order race (12 Dec, "0+2 vs 3+2" before "FORTRESS GUNS 3 bound"):** read in code (B4, 13 Dec): survnet `_join_autoguns` resets `tur_matching_ticks` on a count mismatch and recovers once both sides have bound. So it is a start-up race, not a lasting fault. It cannot be run in the cloud (no Anvil art: n=0 turrets on both sides). The eye check "turret count on the PC vs the laptop" is already a row in `CRV17C/LANROWS/LAN_ROWS_G17STACK.md`, under R7 c2-reh.

**What is left:** nothing cloud-doable for c2-nfix. The open LAN rows (n15 pad-buy (0,0,0), n14 vehicle vanish, n15 Rocket Warthog seat swap, n17 turret count, n21 fps) belong to R7 c2-reh. They need the PC (3b73c817) + laptop, not this item.
