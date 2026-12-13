# hovernoboost_v70: no boost in hover, built to Costa's picks (Monday diff, OFF by default)

**Costa's words (13 Dec, via Claude1):**
- 19:48Z: "For hover mode, I don't think there should be a boost."
- 19:58Z: "I want to keep the rear engine part if they actually have it, but maybe not with the drawbridge because the engines will be pointed downward. But for the trebuchet, yes ... in the trebuchet, you want to be able to maintain a shallower angle, but still travel forward."

The audit behind this is in AUDIT_TABLE.md. All 7 hover craft keep hover, including the Ballista. Built on Sun 13 Dec, cloud. Fiction: a video game.

- **Diff:** `hovernoboost_v70_MONDAY_OFF_on_v3_main895bbfae.diff`
  - Touches 2 game files: `fps/vehicles/flight_hover.gd` (1 line plus a preload) and `fps/v69/hoverweight/hoverweight.gd` (1 line).
  - Adds a reader and a data file: `fps/v70/hovernoboost/hovernoboost.gd` and `data/v70/hovernoboost.json`.
  - Adds 3 test files under `tests/v70hovernoboost/`.
- **Switch:** `flags.hovernoboost_v70` = **false** (Monday diff, default OFF). Env `REACH_HOVERNOBOOST_V70=on|off` wins.
- **PLAY_SAFE.bat line:** `set "REACH_HOVERNOBOOST_V70=off"`, also in PLAY_SAFE_line.txt.
- **Costa's craft picks are one data line:** `values.rear_engines_shift = {"vulture": true, "pelican": false}`.

## What it does with the switch on
| Craft | HOVER today | HOVER with the switch on |
|---|---|---|
| Moth (banshee, space_banshee), light hover | Shift + Space fills the boost bar, which raises the hover top from 55 to 66 m/s | **No boost bar in HOVER.** FLIGHT mode's boost is untouched |
| Drawbridge (pelican), heavy hover | Shift = rear engines, a 0.25 g push along the nose | **Shift does nothing in HOVER** (Costa: its engines point down) |
| Trebuchet (vulture), heavy hover | Shift = rear engines, a 0.3 g push along the nose | **Kept as it is** (Costa: yes). The push is real forward thrust; it fades out above the hover top (65 m/s), so it adds no speed past the cap |
| Crossbow, Ballista, Lich, Cicada, Amalgam dropship | no boost | unchanged |

Today's Trebuchet already does what Costa described, so its numbers are unchanged (rear_thrust_g 0.3, rear_spool_s 1.5).

## Trebuchet nose angle (measured)
Method: `tests/v70hovernoboost/trb_tilt.gd` runs the game's own heavy-hover step, `hoverweight.velocity()`, on a hull with the craft's id. Lift is held at the weight, and Shift is held for 5 s so the engines spool through the switch's gate. It reports the nose-down tilt at which the hull neither speeds up nor slows. Negative means nose up. Log: `logs/hovernoboost/trb_tilt.txt`.

| Speed | Trebuchet, no Shift | Trebuchet, Shift (rear engines) | Drawbridge, no Shift (Shift cut when on) |
|---|---|---|---|
| 20 m/s | 3.1° nose down | 13.3° nose **up** | 8.2° |
| **30 m/s** | **7.0° nose down** | **9.8° nose up** | **18.0°** |
| 47 m/s | 16.8° | **0.1°** (level-nose cruise speed) | past its 40 m/s top |
| 65 m/s (its top) | 30.0° | 16.1° | past top |

**Reading the table:**
- With Shift at 30 m/s, the Trebuchet has more push than it needs. With its nose level it keeps accelerating up to about 47 m/s, and it holds 30 only with the nose about 10° up.
- Without Shift it needs 7° nose down. The Drawbridge needs 18° at the same speed, which is the steeper angle Costa described.
- If Costa wants the Shift cruise to sit at about 30 m/s with a level nose, change `rear_thrust_g` in data/v69/hoverweight.json from 0.3 to about 0.12. That is a one-line tune, and it is **not** in this diff.

## Gates
| Gate | Result |
|---|---|
| APPLY | Clean, with 0 offset and 0 fuzz, on v3 + 895 (+N1). Also clean on v3 + 895 + N1b + diff-03 |
| PARSE | 0 parse errors for flight_hover.gd, hoverweight.gd or hovernoboost.gd in any gauge run. All 6 runs flew HOVER for 240/240 ticks |
| PLAYSAFE | The env name in the line is the reader's. With it set, the reader reports switch=false (red rows) |
| NAMES | 0 hits in the added lines |
| GAUGE | `bash tests/v70hovernoboost/run_gauge.sh <tree>`: real keys, the desert game, Space + Shift held 4 s in HOVER |

These are the gauge rows (logs in `logs/hovernoboost/`):

| Row | Switch | Boost ticks | Speed along the nose, 1 s → 4 s | Result |
|---|---|---|---|---|
| on_banshee (Moth, starts at 60 m/s) | on | **0** | 53.4 → 34.8 (no boost: it falls to the 55 cap and below) | PASS |
| on_pelican (Drawbridge) | on | **0** | 0.0 → 0.0 | PASS |
| on_vulture (Trebuchet) | on | **235** | 1.0 → 12.5 (rear engines push it forward) | PASS |
| **red_banshee** | env off | 237 | 52.8 → 38.6 | **FAIL**, as wanted |
| **red_pelican** | env off | 236 | 1.0 → 8.0 | **FAIL**, as wanted |
| dflt_pelican | data default (OFF) | 236 | 1.0 → 8.0 | FAIL, as wanted (default OFF = today's hover) |

**Not touched:** the C12 Drawbridge, the gunner seat, FLIGHT mode's boost, and the hover list (no craft gains or loses hover). The scrapped boosthover_v70 (CRV17C/BOOSTFIGHTER) is superseded by this switch.
