# CRV17C BOOSTFIGHTER: "Shift does nothing in the Bombard/Moth" (Claude2 cloud, 13 Dec ~19:55Z). Fiction: a video game.
Tree: 8d973774 + I5 v3 + main 895bbfae (+ N1, which touches no flight file). Headless Godot 4.7.2, real keys (tools/realinput/ri.gd), the plain desert.

## Headline: real, in HOVER mode only (fix held for Costa: default OFF)
- **FLIGHT (plane) mode works.** Staged 80 m up at 80% of top speed, real W then W+Shift: boost_active on 179 of 180 Shift ticks on the Bombard (longsword), the Moth (banshee) and the Drawbridge (pelican).
  - Bombard LONG BURN: 256 -> 280 m/s.
  - Moth DASH: 334 -> 420 m/s.
  - The Bombard also boosts on its takeoff roll (rolltakeoff/boost.gd).
- **In HOVER, Shift does nothing on the Moth or the jets that fly the hover scheme, unless Space is held too.**
  - Cause: these craft fly the LIGHT hover model, and `fps/vehicles/flight_hover.gd:65` sets `boost_active = boost_held and float(s.col) > 0.1 and ...`. `s.col` is the lift lever (Space/Ctrl).
  - Moth after a real Space takeoff (HOVER, plane_mode false, flight_state still reads "flight"): W+Shift gives 0/180. W+Shift+Space gives 177/180.
- **The Drawbridge is fine in HOVER** because it flies the HEAVY hover (data/v69/hoverweight.json row): its rear engines run on Shift (`hoverweight.gd:140`). That's why the laptop rig showed boost on the Drawbridge and not on the fighters.
- **Why it's a bug, not a rule:**
  - The old hover tick gated boost on W held (`controller.gd:473 move.y < -0.1`). The Step 6d rebuild (12 Dec) moved it to the lift lever.
  - In the current keys (Costa 4 Dec) W/S is pitch, and light-hover boost only raises the hover top speed (`hover_boost`, flight_hover.gd:165). Needing Space to go faster forward isn't asked for anywhere, and the HUD never says so.
- The other suspects don't clear boost for these craft in these runs: flyfeel.gd:140 (gated on in_space), boost.gd roll_done (takeoff roll only), hoverweight (no Moth/Bombard row), deadstick/airdmg/settle (crash or engines-off only).
- **The laptop rig:** flight_state "flight" with throttle 1.0 fits a craft left in HOVER (in HOVER the state still reads "flight"). The rig most likely never switched to plane mode (Z). The laptop can confirm by printing `craft.plane_mode()`.

## Fix: boosthover_v70, a MONDAY diff, DEFAULT OFF, not in the cut (Claude1 19:24Z: a feel change; Costa only ruled on boost in flight and on the runway)
- Files:
  - `fps/v70/boosthover/boosthover.gd`: reader on the lancetick template, plus `lever_ok(c, col)`.
  - `data/v70/boosthover.json`: **false**.
  - `fps/vehicles/flight_hover.gd:66`: one line, plus a preload.
- ON: in LIGHT hover, Shift boosts while the lever is up (as before) **or** while the hull is off the ground (fewer than 3 gear rays touching). On the ground it's unchanged. The heavy hover and FLIGHT mode are untouched. No assist: Shift only raises the hover top speed, as the code already did with Space.
- OFF (the default): the old line exactly.
- PLAY_SAFE line: `set "REACH_BOOSTHOVER_V70=off"`. To try it: `REACH_BOOSTHOVER_V70=on`.
- Diff: `BOOSTFIGHTER_boosthover_v70_MONDAY_OFF_on_v3_main895bbfae.diff` (git apply --check clean on v3 + 895bbfae). It also carries the probe tests/v70boostfighter/boostprobe.gd.

## Gauge `tests/v70boosthover/g_boosthover.gd` (Moth, real keys)
| row | env =on (green) | data default (off) | env =off (red) |
|---|---|---|---|
| GROUND: Shift alone on the pad | PASS 0/60 | PASS 0/60 | PASS 0/60 |
| LIFT: Space 4 s, in HOVER and airborne | PASS (plane_mode false, 0 contacts, y 27 m) | PASS | PASS |
| HOVER: Shift alone 3 s | **PASS 179/180** | **FAIL 0/180** | **FAIL 0/180** |

Run: `REACH_BOOSTHOVER_V70=on godot --headless --fixed-fps 60 --path . --script res://tests/v70boosthover/g_boosthover.gd` (exit 0 = PASS).
Logs: logs/gauge_envon.log, gauge_default.log, gauge_envoff.log. Probes: logs/probe_*.log.

## Owed / for Costa
- Feel, on the laptop: does a Moth in HOVER with W tilt + Shift reach hover_boost the way Costa expects? The value is in data/v66/bfflight.json (`hover_boost`, default hover_top x 1.4).
- Costa's question: should Shift boost a Moth/jet in HOVER without Space? Yes = turn boosthover_v70 on. No = today's behaviour stays.
