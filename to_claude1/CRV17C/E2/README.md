# CRV17C E2: survnet _host_airhit / _host_claim. The finding holds, and the 200 cap was also breaking SHELLAIR for joiners.

## How to apply
Base: 8d973774 plus CRV17 `00_switches`.
- `crv17c_e2_airhit.diff` (survnet.gd + gauge) applies on that base alone.
- `crv17c_e2_crv17json_doc.diff` adds the flag row and its doc to data/v70/crv17.json. Apply it after CRV17B 13; its context includes that item's lines.
  Without this second diff, the switch is still ON: crv.gd defaults to true.

**Switch:** `crv17c_e2_airhit`, ON. `REACH_CRV17C_E2_AIRHIT=off` gives the old behaviour and is the red.
**Protocol:** unchanged, because this is host-side only.

## Diagnosis (code read, then the gauge below)
- `_host_airhit` paid any class at `minf(raw, 200)`. A rifle round is 12, so a joiner could claim a "rifle" hit of 16x that.
- **The same cap also cuts legal heavy hits.** With SHELLAIR on, a joiner's Bull shell on a craft runs `AirDmg.damage` with raw 160 x 4.5 = 720,
  and `claim_air` sends that raw. The host then cut it to 200. So a joiner's Bull did 200 where the host's own Bull does 720.
- Measured with the red (off): bull 200, spoof_small 200.
- The rocket salvo 6-heavy (260) was already cut to 200 for joiners, even without SHELLAIR.
- `_host_claim`'s 45 m hull reach was the same for every craft. That gives a 5 m Moth a 45 m hit sphere.

## Fix (ON)
- **Cap by class.**
  - small: 90. That is the largest legal gun round (dmg_raw / vehicle_raw 90); rifles are 8-16.
  - heavy: 260 (salvo 6-heavy) x the largest SHELLAIR multiplier in force. That is 1170 with SHELLAIR on, and 260 with it off or under nox.
  - blast / missile / plasma: 200, as before. This is a GUESS: I found no joiner path that claims them above 200.
  - All values come from survnet data `values` (`airhit_raw_max_small`, `airhit_raw_max_heavy_base`).
- **Heavy rate.** heavy/blast/missile claims are capped at 8/s per joiner (`airhit_rate_heavy`). The general 30/s stays.
- **Hull reach.** `_host_claim` hull reach = the craft's half size (foefire box) + 10 m, never above the old 45 m.

## Gauge: tests/crv17c/e2_airhit.gd (exit 0 = PASS)
The gauge sends claim buffers, built byte for byte like `claim_air()`, into the real `_host_airhit`. Only `_vn` and `_world` are stood in.

| Row | ON | Red off |
|---|---|---|
| rifle small 12 | paid 12 x row | same |
| spoof small 200 | capped 90 | 200 paid (**FAIL**) |
| joiner Bull heavy 720 | 720 paid | 200 (**FAIL**) |
| spoof heavy 5000 | capped 1170 | 200 |
| 20 heavy claims at once | 6 paid | 20 paid (**FAIL**) |
| hull reach Moth / Lich | 13.2 m / 45 m | 45 / 45 (**FAIL**) |

- ON: **PASS** (`e2_on.txt`).
- Red: **FAIL** on 5 rows (`e2_red_off.txt`).
- With `REACH_SHELLAIR_V70=off`, the bull and spoof_heavy rows fail as expected: the cap follows SHELLAIR (260) and a joiner's shell is then only 160 (`e2_shellair_off.txt`).

## Still open (not fixed here)
- The class is the client's word. A joiner can label any gun "heavy" and claim up to 1170, 8 times a second.
- Closing that needs a weapon-aware claim: the client sends its weapon id, and the host checks the class and raw against that weapon's row. That is a protocol change, so I left it for Monday.
- Not run on a 2-process LAN pair.
