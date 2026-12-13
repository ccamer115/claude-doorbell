# CRV17C F6: the aircraft turn sweep. A same-result shortcut in open air; near the ground the cost is measured and left alone.

## How to apply
Base: 8d973774 plus CRV17 `00_switches`.
- `crv17c_f6_sweepfast.diff` covers controller.gd, the gauge and the cost probe. It applies on that base.
- `crv17c_f6_crv17json_doc.diff` is the data row. Apply it after B13/E2/E7/F1. Without it the switch is still ON (crv.gd defaults to true).

**Switch:** `crv17c_f6_sweepfast`, ON. `REACH_CRV17C_F6_SWEEPFAST=off` tests every step and is the red.

## Diagnosis (measured, cloud flight lab = the real controller on flat ground)
- `rotate_local_safe` turns in 0.25 deg steps and runs `pose_clear` on every step.
  At a hard turn (yaw 1 + pitch 1.5 + roll 3 deg a tick = 22 pose tests) a Moth at 300 m paid **~0.24 ms a tick** (`f6_sweepcost.gd`).
- Near the ground the open-air test fails, so each step runs the proxy shape tests: about **0.5-1.0 ms per turn** (one axis) at 6-30 m.
- **Bisecting (the review's idea) is not safe.** The sweep stops at the FIRST blocked step. A bisection can jump over a thin obstacle and give a different pose, and in flight code that would be a behaviour change. I didn't do it.

## Fix (ON), open air only
A turn qualifies for the shortcut when all of these hold:
- it is 15 deg or less;
- the craft is flying (`cp66_flying`);
- the open-air test (`cp66_clear`) passes at the start pose and at the end pose.

The end pose is built from the same sub-steps (so it is bit-identical), and the in-between tests are skipped. The skipped tests can only pass:
- the open-air test keeps a 4 m margin round the hull box;
- a 15 deg turn bows a 20 m hull at most 0.17 m off the union of its two end boxes.

Every other turn runs the full sweep.

## Gauge: tests/crv17c/f6_sweepfast.gd (exit 0 = PASS)
The gauge runs 600 turns (yaw/pitch/roll, 0.3-12 deg) at 300 m, 30 m, 6 m and 4 m from a wall box. Each turn runs with the switch off and then on, from the same saved pose.

| Run | Different answers | Max pose diff | Shortcut used | us/turn at 300 m (sweep -> shortcut) |
|---|---|---|---|---|
| ON | **0** | **0.0** | 150 (all the 300 m turns) | **231.6 -> 24.5** |
| red off | 0 | 0 | 0 (**FAIL**) | n/a |

- At 30 m, 6 m and next to the wall the shortcut is never taken, and the cost is unchanged.
- **Golden flight_tape:** the dump is byte-identical with the switch on and off.

## Left as is (needs a design call)
The real cost is near the ground (0.5-1 ms per axis turn). A cheaper test there would change what blocks a turn, which is a flight feel and safety call. I did not change it.
