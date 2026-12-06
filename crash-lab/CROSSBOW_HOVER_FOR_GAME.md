# Crossbow hover model for the game (from the Crash Lab, 6 Dec 2026)

Costa signed this feel off on 6 Dec 01:21Z ("Okay, I like this ... These are good"). Numbers: `crash_lab.json` blocks `crossbow.hover`, `crossbow.ground`, `ground_types` (rev 19). Lab code: `tickHover` / `hoverGround` in lab.js (Crash Lab artifact). Today the game's Crossbow flies the Drawbridge's `tick_hover` (controller.gd), so none of this is in the game yet.

## Flight (per physics tick, craft axes: up u, forward f, right r)
- Gravity always: `vel.y -= 9.8 dt`.
- Lift only along the craft's OWN up axis: `vel += u * lift * dt`, `lift = max(0, coll * share * 9.8 - damp * vel.y * u.y)`, `damp = (max_lift_g - 1) * 9.8 / climb_mps`.
- `coll` (in g): Space drives it toward `max_lift_g`, Ctrl toward `min_lift_g`, hands off toward exactly 1.0, at `(max_lift_g - 1) / lift_spool_s` per second. No tilt compensation: a tilted craft sinks unless the pilot adds lift, and past `acos(1 / max_lift_g)` of tilt (42 deg at 1.35) it sinks even with Space held.
- Settled on the skids, hands off and slower than `land_slide`: `coll` target is capped at 0.6 so the weight sits on the ground.
- Drag: `vel -= vel * min(1, kd * |vel| * dt)`, `kd = 9.8 * tan(top_tilt_deg) / top_mps^2`.
- Stick = turn rates only, nothing levels the craft (`self_level` 0). Each rate moves toward its target at its own acceleration: pitch `pitch_dps` / `pitch_acc_dps2` (slow, lazy), roll `roll_dps` / `roll_acc_dps2`, yaw `yaw_dps` / `yaw_acc_dps2`. Yaw target also gets `- weathervane * clamp((ground speed / top_mps)^2, 0, 1.5) * slip`.
- Keys (Costa 4 Dec, amended 6 Dec 01:05Z): W/S pitch, A/D roll, mouse left/right yaw, mouse up/down does NOTHING, camera locked to the craft's heading, hold Alt = free camera (no yaw while held), Space/Ctrl lift up/down.

## Losing a rotor
- The hit rotor's lift winds down from 1 to `hit_rotor_share` over `hit_spool_s` (rotor momentum; Costa 6 Dec). `share = (1 + rotor_now) / 2`.
- Roll rate bias toward the hit side: `hit_roll_dps * (1 - rotor_now) * coll`.

## Ground contact (Costa 4 Dec four bands)
- At a fresh touch (no contact for 0.25 s) pick the band from sink (along the ground normal) and slide speed; the worse of the two decides. Limits in `crossbow.ground` times the ground type's `sink_x` / `slide_x`.
- Landing: first touch on the skids, sink <= land_sink, slide <= land_slide, tilt <= land_tilt_deg. No damage.
- Kiss: sink cancelled, `kiss_dmg`. Scrape: sink comes back times `hop`, nose pulled down `nose_pull_dps`, `scrape_dmg`. Strike: sink comes back times `bounce`, tumble `tumble_dps * tumble_x` (rotor tip = roll + yaw cartwheel, nose/belly = pitch forward, tail = nose slapped down), `strike_dmg`; tilt over 50 deg is at least a strike. Hard hit (above the strike limits, or over 100 deg of tilt): crash system.
- While touching: grip `friction_g * friction_x` g on the slide; sliding faster than land_slide costs `scrape_dps` a second; lying past 50 deg costs 3x that; under 50 deg the ground pushes it flat onto its skids.

## Ground types (Costa 6 Dec 01:21Z, all craft)
Hard ground: lower sink limits, higher slide limits. Sand: higher sink limits, lower slide limits, spins a strike harder, more grip. For the Drawbridge the same `sink_x` / `slide_x` scale the touchdown judge's sink and ground-speed limits.
