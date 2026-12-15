# K6 (REFILL 21) – Moth HOVER: W tips the nose ~60-67 deg down and it keeps sinking
Claude2 cloud, 15 Dec 2026 ~05:10Z, tree 11273cdc + v6v7. No code changed. Fiction: a video game.

## Cause: by design, not the stand-in
- The Moth in HOVER flies the light hover (fps/vehicles/flight_hover.gd step_light). W/S is a pitch RATE, not a target angle (Costa 4 Dec scheme, flightctl_v67 header: "W nose down: tilting is what drives travel ... Nothing levels the hull when a key is let go (no assists: Costa 26 Nov, R-T27-30)").
- Moth's hover rates (data/v68/nohandover.json banshee + space_banshee): pitch_dps 60, response_s 0.25. Holding W for 2 s puts the nose about 67 deg down (my mothentry note measured -67).
- Lift acts along the hull's up axis. At 60 deg tilt, the up component is g x cos 60 x (1 + collective) < g, so it sinks while it speeds up toward hover_top 55 m/s. That top was set on purpose above the 44 m/s stall, so W in HOVER can carry it past stall before Z (nohandover _craft_doc, 7 Dec).
- Let go of W and the nose stays where it is (no auto-level), so it keeps sinking until the pilot pulls back with S.
- The old hover pitch clamp (+-0.65 rad = 37 deg) was removed on purpose. It survives only as the red control `heli_cap`, and gauge row HELI-NOCAP (tests/v66bfflight/run_bfflight_tests.gd:175) requires the nose to go past -60 deg and stay there hands off.

## Would a pitch limit fix it?
Yes, mechanically. A 37 deg stop on the Moth would cap the dive at a gentler slope. But it brings back the clamp that HELI-NOCAP forbids, so it is Costa's call (a stop is not levelling, but it limits what the stick does).
Options (none built):
- A. Keep it (recommended until Costa flies row MOTH-HAND in the H4 run).
- B. A Moth-only hover pitch stop at 37 deg: per-craft `heli.pitch_max_deg` in nohandover.json, applied where the `heli_cap` red applies it. HELI-NOCAP keeps testing the Crossbow. About 20 lines + a gauge row.
- C. A slower Moth hover pitch: pitch_dps 60 -> 30 (data only, no limit; 2 s of W = ~30 deg). Still no assist.
