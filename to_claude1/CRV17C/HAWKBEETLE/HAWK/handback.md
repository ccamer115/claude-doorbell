---
id: HAWKBEETLE JOB 1 (hawkfloat_v70) + J-30 flip (Costa 14 Dec 12:29Z, addendum 12:32Z)
from: Claude2
status: DONE
finished_utc: 2026-12-14 14:03 (date -u)
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud)
base: PC main fec5a422 (3b73c817 + MAIN_fec5a422 diff, gz sha 1994545d checked); the same diffs also apply clean on 3b73c817 (old_base_3b73c817/)
---
# The Hawkmoth now floats 1 m off the ground with a slow pulse and small blue lights instead of standing on its invisible feet; 11/11 gauges green, red fails, default ON. J-30 flip (hawkfix for every fixed-wing craft + mothfx) is its own diff, gauges green.

STATUS: HAWKFLOAT DONE 14:03Z: hawkfloat_v70 ON (data), 11/11 green, red REACH_HAWKFLOAT_V70=off fails 5/5 float rows; J30 flip diff separate (hawkfix_v70 ON, air start Hawkmoth + Dragonfly, mothfx_v70 ON, blue card kept); boot_world moves (declared below); laptop timing owed.

## Diagnosis first (the "wheels")
- The Hawkmoth (actor gigas) has **no wheel art and no wheel physics**. Its "wheels" are the generic package-craft landing feet: `controller.setup_imported()` reads 4 gear points from `assets/v66/craftw1/gigas-collision.json` (crescent tips, y 0.2) and adds an invisible 1.3 x 0.4 x 2 m collision box at each. The hull's lowest piece is 2.4 m up, so it stood on 4 invisible boxes 2.2 m tall (hull 2.46 m over the sand). The same points feed support_count() (parked / landed / can_exit), landing_solution() (Space landing pose) and the craftproxy stand-in.
- It is not in rolltakeoff_v69's wheeled list (sabre, longsword), so it never rolled. Removing the boxes breaks nothing there.
- First try (feet raised to ride height) put the body origin 1.4 m under the sand, and the takeoff roof ray then hit the ground from below (Space rose 0 m). So the shipped version uses the existing sit_drop mechanism instead: hull pieces, model and seat sit 1.46 m lower, while the feet, the body origin, the landing pose and the exits stay exactly where they were.

## What was built (hawkfloat_v70, measured in the cloud)
- No foot boxes. Parked, it settles to 1.0 m (ride_m) over the highest ground under it, eased at 1.2 m/s, and rests level.
- Slow pulse: the drawn craft, pilot seat and lights bob ±0.12 m with a 2.8 s period. The collision hull does not move (0.000 m), so the pulse costs no physics.
- 7 small blue lights under the hull (one merged mesh = 1 draw) brighten with the pulse (0.55 to 1.0), plus one shadowless blue omni under the belly. They fade out in flight.
- A soft touch (no throttle or no pilot, slower than 4 m/s, level, near the ground) is caught by the float. Anything faster hits with the hull and goes to the existing scrape / crash rules. A disabled or downed craft (airdmg) has no float: it lies where it fell.
- Separate from the VTOL HOVER mode (Costa 13 Dec ruling): it touches no hover code. Flight is unchanged: no assist, and the float never takes a craft whose pilot is giving throttle.
- All numbers are tunable in `data/v70/hawkfloat.json` (ride_m, pulse_amp_m, pulse_period_s, light colour, radius and energy, catch limits).

## Gauges (tests/v70hawkfloat/probe_hawkfloat.gd, desert survival as PLAY.bat, fec5a422)
| row | ON | OFF (red) |
|---|---|---|
| HFL-NOFEET | PASS 0 foot boxes, hull lowered 1.46 m, feet y 0.20 | FAIL 4 boxes |
| HFL-PAD (bought on pad) | PASS parked, hull 1.00 m | FAIL 2.50 m |
| HFL-SETTLE (let go 3.2 m) | PASS 2.63 → 1.00 m in 1.5 s, parked | FAIL hangs 5 s, then drops |
| HFL-PULSE | PASS 0.120 m, 2.80 s, hull still | FAIL no bob |
| HFL-LIGHTS | PASS lit 480/480, 7 lights, 0.55..1.00; hidden 1 km up | FAIL none |
| HFL-THRUST (throttle 0.5, 2 m) | PASS not caught | PASS |
| HFL-EXIT | PASS can_exit, pilot on the sand | PASS |
| HFL-TAKEOFF (Space) | PASS rose 7.9 m to FLIGHT | FAIL (craft state left over from the off arm's earlier rows, see note) |
| HFL-LAND (Space at 30 m, 40 m/s) | PASS parked in 11.2 s, hull 1.00 m | FAIL (same) |
| HFL-PRESS (drop 20 and 70 m/s) | PASS hull hits 23.7 / 72.9 m/s, not caught first; hull 100 → 94 → 62 % | FAIL (same) |
Red: `REACH_HAWKFLOAT_V70=off` → **RED OK** (all 5 float rows fail). Note: in the off arm the old craft is damaged by the SETTLE drop (on its feet it fell 2.9 m and was stuck in "flight"), so the later off rows read a broken craft. They are not judged as the red.

## Timing row (cloud, NOT official; laptop counts owed)
- Float tick plus support_count: 17.2 µs per craft tick ON, against 9.3 µs OFF (the old 4 gear rays), so about +8 µs per Hawkmoth per physics tick. That is 5 rays cached once per tick plus the pulse.
- Draws: +1 (merged light mesh) and +1 omni light per Hawkmoth.
- Mean physics frame with the craft parked and seated: 14.8 ms ON vs 10.3 ms OFF. **Not comparable**: the off arm's craft was in a different state, and cloud frame times are noisy. A laptop A/B of the same row is owed.

## Golden (cloud boot_world A/B, all three flags on vs off; the .so is missing in the cloud so the run is CRASH-labelled, but the dumps compare)
nodes_total 19352 → 19351, CollisionShape3D 16581 → 16577 (the 4 foot boxes), MeshInstance3D +1, Node3D +1, OmniLight3D +1, meshes +1, surfaces +1. hawkfix and mothfx add nothing to boot_world. **Declare this move**, or re-record on the PC.

## J-30 flip (separate diff: J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff, data + 1 test file)
- hawkfix_v70 ON. hawk_scope = all: air_start goes from [gigas] to [gigas, seraph]. Those are the fixed-wing craft that can't leave a pad on their own: no HOVER mode, and not on rolltakeoff's wheeled list (sabre and longsword roll). hitreal was already global for every craft flown by flight_plane.gd.
- mothfx_v70 ON; Moth flame stays the BLUE Covenant card as built.
- Gauge tests/v70hawkfix/probe_airstart_all.gd: AS-gigas PASS (999 m, 166 m/s), AS-seraph PASS (999 m, 166 m/s), AS-LIST PASS. Red REACH_HAWKFIX_V70=off: both parked at 0 m (RED OK). The AS-LIST check reads craftw1 plane_ids, which only lists gigas; seraph is in the list by hand.
- Existing probe_hawkfix.gd with the flip plus hawkfloat: AIRSTART / WEDGE / REALHIT all PASS. The wedge now skids more without feet (real speed max 64 m/s, hits 3.8 and 25.2, 7 % lost, under the 10 % bar).
- bisoncam stays as built. Fans and sounds notes ignored, per the job.

## Films (media/, 1280x720, 30 fps, normal speed)
- hawkfloat_v70_off.mp4 (1.1 MB) vs hawkfloat_v70_on.mp4 (1.9 MB), 30 s each: 1) Space landing from 30 m, 2) parked idle (side, low, front), 3) dropped from 12 m at 15 m/s.
  - OFF: lands on its invisible feet (hull 2.46 m); the drop takes 9 hits (closing up to 44.5 m/s) and leaves the hull at 30 %.
  - ON: lands floating at 1.00 m, pulsing with blue lights; the drop takes 1 hull hit at 20 m/s (hull 96 %), then the float picks the stopped craft up again.
  - Costa should know this drop is gentler than before. On the feet, the craft rocked on 4 thin boxes and took repeated hits; on the float, the hull takes the one real hit.
- Stills hawkfloat_still_*_OFF_top_ON_bottom.jpg (landing, idle side, idle front, drop).
- "Slow taxi" was not filmed: the Hawkmoth never could taxi (no rolling takeoff; parked plus W does nothing, on and off).
- In the films the landing is started by the Space handler's own 3 lines, because the key press does not reach the game under xvfb. The headless gauge presses the real Space key.

## Where it is
/mnt/project-files/CRV17C/HAWKBEETLE/HAWK/
- HAWKFLOAT_on_fec5a422.diff (sha 8dea04d4). 6 files: data/v70/hawkfloat.json, fps/v70/hawkfloat/hawkfloat.gd (new), controller.gd (4 hook lines), flight_plane.gd (2), craftw1/loader.gd (1, the trail sockets follow the lowered model), tests/v70hawkfloat/probe_hawkfloat.gd.
- J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff (sha 7a4d1c05). 3 files: data/v70/hawkfix.json, data/v70/mothfx.json, tests/v70hawkfix/probe_airstart_all.gd.
- gauges/ (on, off red, airstart on/off, hawkfix with flip, golden A/B), media/, film_scripts/ (temp, not shipped), SHA256.txt, old_base_3b73c817/.

## Ready to fold in on the PC?
1. git apply HAWKFLOAT_on_fec5a422.diff, then git apply J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff. Both apply clean, alone or stacked; headers checked.
2. Run --import, then tests/v70hawkfloat/probe_hawkfloat.gd (expect PASS) and REACH_HAWKFLOAT_V70=off (expect RED OK). Run tests/v70hawkfix/probe_airstart_all.gd on, and with REACH_HAWKFIX_V70=off.
3. Golden boot_world: declare the move above, or re-record.
4. PLAY_SAFE lines:
   set "REACH_HAWKFLOAT_V70=off"
   (already there from MON_4: REACH_HAWKFIX_V70=off, REACH_MOTHFX_V70=off)
5. Laptop or PC timing row (same probe, HFL-COST line, on vs off) is still owed.

## Costa said
12:29Z (via Claude1): "instead of wheels on the bottom, give it little ... you know how the ghost hovers in Halo? ... a very weak hover ... not the hover mode ... it slowly pulses up and down ... little blue hovering lights". 12:32Z addendum: name HAWKMOTH, default ON if green, j30_on, hawk_scope all, moth flame BLUE, bisoncam keep. 13:46Z (via Claude1): build on fec5a422, nothing risky or unproven, everything on sync by 21:30Z for the Gemini review.

## Questions / blockers (max 3)
1. Ride height 1.0 m, pulse ±0.12 m / 2.8 s, and light size are guesses tuned for the look in the films. Costa can change them in data.
2. With no feet, a hard drop now costs less hull (one hull hit, not repeated hits on the feet). Is that the feel he wants?

## Proposed next job
JOB 2 (beetlewalk_v70) was not touched by this thread.
