# B7-BOUNCE-SIM: real rebound for the small craft (13 Dec ~18:25Z, cloud)

**Answer: 8.5 m was never simulated. A rigid-body check says about 1.5 m on hard ground (one hop) and no hop at all on sand.** The data diff brings the scripted skid down to 1.65 m for all five small craft; gauge PASS ON, red catches the old 10.5 m.

## 1. Where the skid-skip and 8.5 m come from (plainly)
- It is a **scripted rule**, not a simulation: crash.json touchdown skip (27 Nov "more violent" pass, marked unratified).
  Up speed = sink x skip_k 0.6 x small-class skip_x 1.35 = 15 m/s x 0.81 = ~12 m/s, so ~7.5 m ballistic, plus the slam pitch-up = 8.5 m in game.
- **Unvalidated.** No Crash Lab, PyChrono or physics run ever checked it. It has no mass in it, so Moth, Seraph, Falcon, Hawk and Sabre all hop the same height.
- It only fires on **hard** ground. The crash manager never skips on sand (sand_keep). The cloud gauge read "hard" everywhere because the splat PNGs are not in the cloud tree.

## 2. Physics check (method and why)
- Method: Godot's own **Jolt** physics (the game's engine, nothing to install), rigid box per craft at 240 Hz, offline only (tests/v70wreckdig/bounce_phys.gd; no runtime physics added to the game).
- Case = the gauge's skid case: 15 m/s sink, 50 m/s forward, pitch -5 and +5 deg.
- Boxes (assumed, from model sizes): Moth 9x2.2x7 m 4.5 t; Seraph 18x3x14 m 15 t; Falcon 13x3.2x5 m 7 t; Hawk 14x3.8x12 m 9 t; Sabre 22x4x12 m 20 t.
- Grounds: sand (restitution 0.05, friction 0.7), hard (0.25, 0.5), and a bouncy ceiling case (0.40) to show the upper limit.
- **Guessed, not measured:** restitution. It decides the answer. NASA crash-test reports (NTRS 20100019313, 20110004030) give no hull restitution number.

## 3. Real rebound per craft (lowest point of the hull off the ground; centre of mass in brackets)
| Craft | Sand | Hard | Bouncy ceiling (e 0.4) | Old script |
|---|---|---|---|---|
| Moth (banshee) | 0.03 m (0.31), no hop | 1.1-1.3 m (1.5-1.6), 1 hop | 4.7-6.1 m, 2-5 hops | 8.5 m |
| Seraph | 0.07 m (0.70), no hop | 1.1-1.4 m (1.5), 1 hop | 4.6-5.8 m, 1 hop | 8.5 m |
| Falcon | 0.05 m (0.48), no hop | 1.2-1.3 m (1.5-1.6), 1 hop | 3.2-4.9 m, 1-3 hops | 8.5 m |
| Hawk | 0.06 m (0.53), no hop | 1.1-1.4 m (1.5-1.6), 1 hop | 3.3-4.7 m, 2-3 hops | 8.5 m |
| Sabre | 0.08 m (0.87), no hop | 1.1-1.5 m (1.5), 1 hop | 4.6-5.9 m, 1-2 hops | 8.5 m |
Stops after ~83 m (sand, 4.7 s) and ~119 m (hard, 6.4 s). Log: logs/bounce_phys.log.

## Data diff (B7_bounce_sim_on_v3_wreckdig.diff)
Sits on I5 v3 + wreckdig_v70 + B7_wreckdig_pertype_gauge.diff (wreckdig_v70 is not in v3 itself).
- data/v70/wreckdig.json small.skid: skip_k 0.12, skip_k2 0, skips_max 1, plus a note on where the number comes from.
- tests/v70wreckdig/test_wreckdig.gd: new check, small-craft skid rebound <= 2.0 m (SMALL_SKID_MAX_M). Red also counts the old big hop.
- tests/v70wreckdig/bounce_phys.gd: the physics check (test-only).

## Gauge (switch ON in data; red = REACH_WRECKDIG_V70=off)
| skip_k | Moth skid rebound | Result |
|---|---|---|
| 0.27 | 2.78 m | FAIL (seen failing; limit was 2.5 then) |
| 0.18 | 1.98 m | tuning run |
| 0.15 | 1.81 m | tuning run |
| **0.12** | **1.65 m, 1 bounce** | **WRECKDIG: PASS** on all 5 small craft |
| red (off) | 10.54 m | WRECKDIG-RED: PASS (old hop seen) on all 5 |
The ~1.2 m above the ballistic hop comes from the slam pitch-up. All five get the same 1.65 m because the scripted rule has no mass.
Cloud caveats: ground always reads "hard"; stand-in dropship model. A laptop run on the desert with real splats should show **no hop on sand**.
