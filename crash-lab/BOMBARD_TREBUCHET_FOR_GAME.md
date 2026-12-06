# Bombard + Trebuchet numbers for the game (Crash Lab rev 23, 6 Dec 2026)

Numbers: `crash_lab.json` in this folder. Lab page: claude.ai artifact GAGmwYac5bjPFgGhdEjn5H.

## Bombard (ex-Longsword): SIGNED OFF by Costa 6 Dec 02:53Z ("Great I like this feel as is")
Block `bombard`. Same fast-flight and fall model as the Drawbridge (see FREE_FALL_MODEL_FOR_GAME.md), own numbers:
- `craft.tuning.rollRate` 0.7 rad/s healthy; after the hit `deadstick.roll_x` 0.5, `turn_x` 0.35, `pitch_x` 0.75, `jam_x` 0.2, `jam_bias_dps` 7.5.
- NEW `free.roll_acc_x` 0.4: multiplies the angular acceleration on the ROLL axis only (the stick and the dead-engine pull both go through it). Costa: the weight is spread along a very wide wing, so it is slow to start and stop rolling and the engine pull builds slowly.
- NEW `healthy.thrust_static_g` 0.9: full-throttle thrust at a standstill; thrust(V) = lerp(static, level drag at top speed, (V / top)^2). More shove when slow (stall recovery costs about 0 to 150 m), top speed unchanged. Keep under 1.0 or it hangs on its engines.
- `free.soft_full_mps` 70, `free.thrust_g` 0.5 after the hit, `free.stall_drag_g` 0.4, `deadstick.buffet_roll_dps` 5.
- Touchdown: belly ground speed up to 0.5 of top, fatal above 0.8 of top, fatal tilt 30 deg, fatal sink 25 m/s. Each is multiplied by the ground type (`ground_types`: sand sink_x 1.25, slide_x 0.8, tumble_x 1.3, friction_x 1.2; hard sink_x 0.8, slide_x 1.25).
- Stall warning HUD: amber when |nose vs path| is over 75% of `free.stall_deg`, red when stalled.

## Trebuchet (ex-Vulture): FIRST PASS, not signed off
Block `trebuchet`. Crossbow hover model (CROSSBOW_HOVER_FOR_GAME.md) plus:
- `hover.lift_fans` 4: a hit fan costs a quarter of the lift, share = (4 - n + n * rs) / 4 for n hit fans; roll bias = sum over hit fans of (left +1 / right -1) * hit_roll_dps, pitch bias = sum of (front -1 / rear +1) * hit_pitch_dps, both times (1 - rs) * lift demand.
- Rear engines on HOLD SHIFT (Costa 6 Dec 01:32Z): spool over `rear_spool_s`, push `rear_thrust_g` along the nose, tip the nose down `rear_pitch_dps` at full push.
- Two OPPOSITE corners out (Costa 6 Dec 03:01Z, rev 25): the steady pulls cancel, so add a knife-edge: lean = (nose-down angle + bank toward the dead FRONT corner) / sqrt(2); pitch and roll get an extra rate of `hit_diag_gain` (1.0 deg/s per degree) x lean toward the dead corner it leans to, times (1 - rs) x lift demand, capped at `hit_diag_cap` (1.5) x the one-fan pulls. The hit also jolts pitch and roll by up to 2.5 deg/s so it never starts balanced.
