---
id: Q20 STALLPAIR (Costa ruling 14 Dec 13:35Z)
from: Claude2
status: DONE
finished_utc: 2026-12-14 14:30Z (date -u)
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Trebuchet top 150 / stall 40, Ballista top 180 / stall 40: stallpair_v70 ON, flown on the game's own controller, red fails

Base: PC main **fec5a422** (3b73c817 + RED/in/MAIN_fec5a422 diff). Diff `stallpair_v70_on_main_fec5a422.diff` **sha 5d8f92c2**, 8 files
(`grep '^diff --git'` checked; `git apply --check` on a clean fec5a422: applies).

Costa (13:35Z via Claude1): "Trebuchet max speed should be 150 with a stall of 40, ballista max should be 180 with a stall of 40."

## What changed
- data/v70/stallpair.json (flag stallpair_v70 ON; values.stallpair_rows vulture {top 150, stall 40}, hawk {top 180, stall 40}) + reader fps/v70/stallpair/stallpair.gd.
- Top: fps/v66/bfflight/loader.gd air() hands back the row with the ruled top, so every reader sees 150 (tuning maximum, feed-forward, hover, the stall model's reference speed). 1 line.
- Stall: fps/v69/stallflight/stallflight.gd own_stall_mps() and fps/v66/bfflight/jetstall.gd stall_mps() return 40 for both. 3 lines each.
- data/v70/swreg.json: the stallpair_v70 entry (no new swreg red). Own key name stallpair_rows so dupkeys adds no group (main's 20 red unchanged).
- PLAY_SAFE: `set "REACH_STALLPAIR_V70=off"`

## Numbers used (MEASURED from data at fec5a422)
| craft | top | stall | Shift top | note |
|---|---|---|---|---|
| Trebuchet (vulture) | 243 -> **150** | derived 68.7 -> **40** (derived at 150 would be 42.4) | **150 (no boost top)** | the data says otherwise on the boost: air table boost_x 0, boost.json "HEAVY PUSH" top_frac 0 (thrust only, to 0.8 x stall). So no 196. If Costa wants a Shift top, 150 x 1.306 = 196 is one data line. |
| Ballista (hawk) | 180 (unchanged) | 50 -> **40** | **235** (180 x boost_x 1.306 from the table; the coordinator's 1.309 is not in the data) | |

## The three stall rules at the new numbers (tests/v70stallpair/g_stallpair.gd, RULES rows)
- Trebuchet: R1 top/stall 3.75 (>= 2.5) ok; R2 Shift entry 32 m/s > hover top 12 ok; R3 drag factor 0.889 (>= 0.3) ok.
- Ballista: R1 4.50 ok; R2 Shift entry 32 > hover top 30 ok but **only 2 m/s margin** (was 40 vs 30); R3 0.617 ok.
- No rule fails. If the PC row shows the Ballista hanging in the hover/flight hand-over, the smallest change is hover_top 30 -> 28 (one data number), not a stall change.

## Checks run
- Static gauge g_stallpair.gd: ON 9/9 PASS. Red REACH_STALLPAIR_V70=off: 6 rows FAIL (top 243, stalls 68.7/97.2 and 50).
- Flown rows on the game's own dropship controller (tests/v69stallflight/stallflight.gd, via tests/v70stallpair/run.sh; run_sh_output.txt):
  - topspeed: Trebuchet ON 150 m/s of 150 (off: 243); Ballista ON 179 of 180 (off 180). PASS.
  - nostop (throttle shut, level): Trebuchet ON lowest airspeed 38 m/s, stalled, lost 487 m (off: 65 m/s, 981 m). Ballista ON 37 m/s, 529 m (off 47 m/s, 635 m). PASS.
- Not run in the cloud: real-input flown rows (mouse/keys), boost, take-off.

## Flown PC rows owed
1. RIFLIGHT sf_fly per craft (tests/v69stallflight/ri_stallflight.gd --row=sf_fly), Trebuchet and Ballista: Z into FLIGHT, stall, nose falls through, pull-out.
2. TOP-REACH/TOP-CAP real input: Trebuchet 150 cap; Ballista Shift top 235.
3. Ballista hover -> flight hand-over with Shift (the 2 m/s R2 margin).
4. Trebuchet HEAVY PUSH from standstill: still pushes to 0.8 x stall (now 32 m/s).
5. Golden flight_tape: changes if it flies the Trebuchet or Ballista (intended); record ON.

## Questions (max 3)
1. Trebuchet Shift top: keep none (data: HEAVY PUSH is thrust only), or add 196?
14:53Z Costa (via Claude1): Trebuchet Shift stays thrust-only; stallpair_v70 5d8f92c2 stands; Q20 CLOSED
