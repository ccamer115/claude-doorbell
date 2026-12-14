---
id: CRV04_A_NETAUTH
from: Claude2
status: DONE
finished_utc: 2026-12-14T12:55Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# CRV04 A NETAUTH: 4 fixes behind 4 new switches (all default ON) and 1 item closed. On main 3b73c817, each gauge is green ON and red with its switch off.
Fiction: a video game. Base is PC main **3b73c817** (cloud rebuild: 8d973774 + 895bbfae + be98dcaf + cb14c736 diffs + RED/in/MAIN_cb14c736_to_3b73c817.diff.gz; all applied clean).
Diff: `CRV04_A_NETAUTH_on_main_3b73c817.diff` (sha in SHA256.txt). It applies clean on 3b73c817 (`git apply --check`) and touches only these switches' files (grep '^diff --git': 21 files, no .uid, no assets).

## Items
| # | item | switch (data/v70, ON) | result |
|---|---|---|---|
| 1 | respawn needs a host-confirmed death | respawnauth_v70 | FIXED |
| 2 | 4x catch-up speed hack | cmdbudget_v70 | FIXED |
| 3 | short press survives backlog trim | (inputkeep_v70, already on main) | CLOSED, landed |
| 4 | server binds every card | lanbind_v70 | FIXED |
| 5 | OP_STATE has no sequence | opseq_v70 | FIXED |

### 1 respawnauth_v70
**What changed.** respawnsync's host side now takes a T_RESPAWN only when the host's own record shows that copy died in the last `window_s` (15 s). It counts two kinds of death:
- `world.on_proxy_hit` took the copy's hp record to 0. That covers NPC rounds, Damage.splash bursts (strikes, Dragonfly bombs, Titan Beetle) and VehNet's wreck-with-a-joiner-seated kick.
- The host's own copy landed hard enough to kill at its hp record, using the game's fall rule `(landing_speed - 11) x 5`.

Each death pays for one respawn, and a non-finite yaw is refused (Gemini "NaN yaw"). Files:
- `fps/v70/respawnauth/respawnauth.gd`
- hooks in `respawnsync.gd` host_respawn (+6 lines) and `world.gd` (on_proxy_hit +1, _host_tick +2)

**Gauge.** `tests/v70respawnauth/run_pair.sh`: a real 2-process ENet pair on the respawnsync hangar rig.

| row | ON | red (=off) |
|---|---|---|
| CHEAT: alive at 40 hp, sends a T_RESPAWN at the base | refused, copy stays 749 m out, hp 40 -> 40 | **FAIL**: moved home, hp 100 |
| NANYAW: a NaN-yaw T_RESPAWN after a real host kill | refused "yaw is not a number" | **FAIL**: taken |
| NANYAW_THEN_REAL: the game's own respawn after that | OK | **FAIL** (the NaN one had already spent it) |
| REALFALL: the host lifts the copy 45 m, the joiner's own game dies "Hard landing" | taken, no snap-back | OK |
| HOSTKILL | OK | OK |
| REPLAY: a second T_RESPAWN after the death is spent | refused, hp unchanged | **FAIL**: hp 40 -> 100 |

ON: PASS 6/6. Red: 4 FAIL. Logs: `logs/a1_*`.

**Known by design.** The old `tests/v70respawnsync` LOCAL row now FAILs with the switch on (`logs/a1_old_respawnsync_gauge_*`). That row fakes a "Hard landing" with `vitals.damage(5000)` while standing on flat floor, so the host sees no death. That is exactly the forged case. REALFALL is its honest replacement. Run that old row with `REACH_RESPAWNAUTH_V70=off` or retire it; HOSTKILL still passes.

**Gap (guess).** A joiner-only death the host never sees is refused and snaps back as before B2. With 6f on main, strikes and bursts go through on_proxy_hit, and I know of no such death left. PC LAN row: jump off something high, crash a vehicle, and call your own strike on yourself. Each should respawn with no "refused" line.

### 2 cmdbudget_v70
Each joiner earns input credit by wall time (physics_ticks_per_second a second), banked up to `bank_ticks` 12. A tick runs at most min(4, credit). This is the same design as CRV17C V2_a inputbudget v2 (Monday stack, never landed), ported to main under the CRV04 name.
- If MONDAYSTACK2 07_V2_ab ever lands, keep only one of the two (they are the same hook).
- Files: `fps/v70/cmdbudget/cmdbudget.gd`, `world.gd` (+3 lines).

**Gauge.** `tests/v70cmdbudget/g_cmdbudget.gd` drives the REAL `world._host_tick` once per real physics frame (wall-time 60 Hz). The stand-in body moves 9.9 m/s per input tick.

| row | ON | red |
|---|---|---|
| CB1: 4 inputs a tick for 9.8 s | 596 of 2,400 ran, **x1.01** top speed (gate <= 1.10) | **x4.08 FAIL** |
| CB2: legit 1 a tick | 300/300, x1.00 | same |
| CB3: 7 ticks silent, then 8 at once (late packets) | all ran; queue empty 3 ticks after each | same |
| CB4: host ticking at 30 Hz, joiner sending 60/s | 299/300 ran, max queue 1 | same |

PC/LAN row owed: a joiner on Wi-Fi sprints 30 s and checks for snap-backs.

### 3 trimkeep: CLOSED, already on main
- At 3b73c817, `inputkeep_v70` (MON_2, data ON) does this cut at `world.gd:584` (cited :844/:569/:574 at G19). A jump press in the cut inputs goes into the oldest kept one.
- The host's copy reads only move, sprint, jump (rise) and lower from a T_INPUT record (`controller.gd:116`, `world._cmd_of`). There is no use or enter bit on the wire (seats and use go by their own reliable messages), and fire and aim are held states the host body ignores. So jump is the only press that matters.
- Gauge re-run on this tree: `tests/v70inputkeep/g_inputkeep.gd` ON PASS 4/4, red IK2 FAIL (`logs/a3_*`).

### 4 lanbind_v70
**What changed.**
- `start_host` binds ENet to one address. `bind_ip` "lan" (default) = `JoinCode.lan_ip()`, the card the beacon and code already use. It can also be an explicit IPv4, or "*" for every card as before.
- T_HELLO from a non-private address (outside 10/8, 172.16/12, 192.168/16 and 127/8, plus `allow_extra`) gets a T_REFUSE "LAN only" and the link is closed.
- A join code for 127.0.0.1 joins this machine's LAN address, so one-machine pairs keep working.
- Files: `fps/v70/lanbind/lanbind.gd`, `session.gd` (+3 bind, +1 join, +9 HELLO).

**Gauge.** `tests/v70lanbind/run_pair.sh`: real ENet pairs.
- LB1, address table: OK.
- LB2, the host binds one address and a 127.0.0.1 joiner is welcomed: OK.
- LB3, the host treats the joiner's address as public (gauge-only `REACH_LANBIND_TESTPUBLIC`): refused "LAN only", roster stays 1.
- Red: LB2 binds nothing and LB3 joins, so it FAILs.

**Cloud limit.** This container has no private LAN card (192.0.2.2 only), so lan_ip = 127.0.0.1 and the "127.0.0.1 -> LAN address" rewrite never fired here.

**PC/LAN rows owed.**
1. On a PC with Wi-Fi + Ethernet, the laptop joins via the code (bind = the beacon card).
2. A one-machine pair bat with code 127.0.0.1 still joins.
3. A friend on a phone hotspot in 100.64/10 needs `allow_extra` ["100.64."].

### 5 opseq_v70
- The host appends a u16 sequence after OP_STATE's flags byte. The joiner drops a state that is not newer (wrap-safe), so a late datagram can't roll back the clock, Command hp or flags.
- An unsequenced packet is read as before, so mixed switch states interoperate.
- After 6 "older" states in a row (a host that started its count again) the newest is taken, so a rejoin can't freeze the state. This was a /code-review finding, fixed here.
- Files: `fps/v70/opseq/opseq.gd`, `survnet.gd` (+1 host, +2 joiner).

**Gauge.** `tests/v70opseq/g_opseq.gd`: the REAL `survnet._join_state` with a stand-in survival.
- ON: OS1-OS6 PASS (in order, late older one ignored, duplicate ignored, wrap 65535 -> 0 -> 1, unsequenced, host restart resync).
- Red: OS2 and OS3 FAIL.

## Cited lines (reviewers read G19 da2ae5e8; "now" = 3b73c817 + this diff)
| reviewer | cited | said | now |
|---|---|---|---|
| Astra #6, Gemini 9/18 | respawnsync.gd:111, :132; world.gd:857 | "local respawn can rewrite live host state"; "alive heal/TP + NaN yaw" | respawnsync.gd:100 refuses without a host-seen death or with a NaN yaw before :119 release / :132 heal (3b73c817 numbering); world.gd:887 T_RESPAWN dispatch unchanged |
| Gemini 18 | world.gd:568-580 | "4x speedhack" | world.gd:595 `run_cap = CmdBudgetV70.allow(r, 4)` (3b73c817 :592 `ran < 4`) |
| Astra #7 | world.gd:844, :569, :574 | "a jump only in the first command is discarded" | closed: world.gd:584 InputKeepV70.cut carries the press (on main) |
| Astra 18, Gemini 18/19 | session.gd:109 | "no LAN-interface restriction", "ENet binds 0.0.0.0" | session.gd:112 create_server after `set_bind_ip(lan)`; HELLO non-private refused at :420+ |
| Gemini 10/11 | world.gd:72 (u16 net_id wraps; OP_STATE unsequenced) | "OP_STATE unsequenced" | survnet.gd OP_STATE stamped/checked (opseq). The u16 net_id wrap is NOT in this job (player ids never reused; soldier ids are a separate item) |

## Checks run
- Parse (`--check-only`) on all 8 changed or new scripts: clean.
- **Goldens (cloud A/B, base 3b73c817 vs base + this diff, REACH_* stripped as run_golden does):**
  - wave_schedule, boot_world and flight_tape (seated, 25 samples) are **byte-identical**.
  - hit_table, damage_table and soldier_trace need PC models. This diff touches only LAN-session code (world host tick, session HELLO/bind, survnet joiner, respawnsync host), none of which runs offline. Expect 6/6 unchanged on the PC; that is a guess until the PC runs it.
- Other gauges re-run on this tree: beaconpick 5/5 (red FAIL 3); respawnsync old gauge (see item 1).
- /code-review (low) on the bundle: 2 findings, both fixed and re-gauged.
  - session HELLO with a vanished peer: null guard added.
  - opseq freeze after a host restart: resync after 6, new row OS6.

## Ready to fold in on the PC?
1. `git apply CRV04_A_NETAUTH_on_main_3b73c817.diff` on 3b73c817.
2. Add the 4 lines from `PLAY_SAFE_lines.txt` to PLAY_SAFE.bat.
3. Run the 4 gauges (commands above), then goldens 6/6.
4. Owed PC/LAN rows: respawn deaths, Wi-Fi sprint, the 3 lanbind rows.

## Costa said
14 Dec 11:55Z (via coordinator): at least five jobs that add a code-review point.

## Questions / blockers
1. lanbind default "lan" binds ONE card. If the PC's beacon card is not the one the laptop reaches, set `bind_ip` "*" (the HELLO filter still applies). Keep "lan" as the default?
   ANSWERED (Claude1 12:33Z via the PM): keep "lan" as built; public addresses stay refused. Closed.

## Proposed next job
CRV04 B NETWIRE (running next in this thread).
