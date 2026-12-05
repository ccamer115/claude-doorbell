# Dead-stick without handholds: what the game must change

Costa, 5 Dec 2026 18:27Z and 18:30Z (firm): the scripted "last pull-up" is a handhold and "needs to absolutely go away in the game". No script may take the stick, hold the nose, or limit it.

## What to remove (game, `fps/v66/crash/deadstick.gd`, switch `crashctl_v66`, `data/v66/crash.json` `deadstick.model = "path"`)
- `_path_pitch` (line 264): the flare / float / stall phases drive the nose themselves; the glide_min / glide_max clamps; the automatic sag to `glide_deg`.
- `_path_motion` (line 294): sink and speed follow a script (`flare_s`, `flare_bleed`, `float_sink_mps`), not physics.
- `nose_cap` (lines 127 to 138) and the 4x pitch acceleration in non-glide phases (line 140).
- The "PULL UP NOW / flare below N m" prompt goes with it (`flight_message`, line 208).

## What replaces it (the lab's FREE model, `lab.js` `tickDeadFree`)
Attitude comes only from the stick, at the craft's own rates times `turn_x / pitch_x / roll_x`, with the jam (`jam_x`, `jam_bias_dps`) and the buffet kept. Then, per tick:
- `aoa` = angle between nose and velocity in the pitch plane.
- `CL = aoa / stall_deg` up to the stall, then it falls to 0.45.
- lift = `lift_g * g * (V / Vref)^2 * CL`, perpendicular to velocity toward the hull's up (so bank turns it). `Vref = glide_frac_path * top_mps`.
- drag = `g * (V / Vref)^2 * (drag_g + induced * CL^2 + stall_drag_g if stalled)` against velocity.
- gravity; sideways velocity dies at `side_k` per second.
- `weathervane` = 0 (the hull never turns itself).

## Numbers
One file: `/mnt/project-files/crash-lab/crash_lab.json`, block `free` (plus `deadstick` for the kept keys). Lab defaults today: lift_g 5.0, drag_g 1.2, induced 1.5, stall_deg 18, stall_cl 0.1, stall_drag_g 0.6, acc_x 3 (control snap), deadstick.pitch_x 1.6, side_k 1.5, weathervane 0. Costa is still tuning these in the lab; take the block as it stands when he says the feel is right.

## Rules for the build
- New switch (suggest `crashfree_v68`), old path kept behind it for the put-back.
- The touchdown judge and everything after contact stay as they are.
- Gauge: with no stick input the nose angle changes only by the jam pull and buffet (red control: the old script on).
- Lab page: https://claude.ai/artifact/GAGmwYac5bjPFgGhdEjn5H

## EXACT MODEL (lab v4, 5 Dec 2026 18:37Z; numbers UNTUNED, Costa is still flying it)

Differences from the placeholder Claude 1 described:
- **Lift:** `lift_g * g * (V/Vref)^2 * CL`, capped at `(V/Vref)^2 <= 6`. `CL = aoa/stall` linear up to the stall; past it `CL = sign * max(stall_cl, 1 - (|aoa/stall| - 1) * 2.5)` (a sharp drop to a floor, not a plateau). CL goes negative for negative AoA (symmetric).
- **Lift direction:** the hull's up axis with its component along velocity removed (so bank turns the path).
- **Drag:** `g * (V/Vref)^2 * (drag_g + induced * CL^2 + stall_drag_g if stalled)`. There is NO flat-plate sin^2(AoA) term; `stall_drag_g` is the only post-stall extra.
- **Side force:** not a force curve. Each tick the velocity's component along the hull's right axis is cut by the share `min(1, side_k * dt)` (first-order decay of sideslip, about 1/side_k seconds).
- **Authority does NOT scale with airspeed.** Stick rates are the craft's tuning rates times `turn_x / pitch_x / roll_x`, at any speed. Only `weathervane` scales with `(V/Vref)^2`, and it is 0.
- **Dead-engine pull:** a constant rate bias on the stick targets, toward the dead side: roll target += `jam_bias_dps`, yaw target += half of it. Stick authority toward the dead side is multiplied by `jam_x` (roll and yaw only, not pitch).
- **Buffet:** sinusoidal rate kicks on roll and pitch (same formula as deadstick.gd's path model, phase 1.37 in the lab; the game hashes the craft name).
- **Gravity:** plain 9.8 on velocity.y. No throttle, no script, no nose limits.
- **Order per tick:** read AoA and slip from the OLD attitude, update the three angular rates with `move_toward` (limit `angularAcceleration * acc_x * dt`), add buffet, rotate (local yaw about UP, pitch about RIGHT, roll about BACK, in that order, same as deadstick.gd), recompute AoA from the NEW attitude, then gravity, lift, drag, side decay on velocity (semi-implicit: velocity first, then position).
- **Signs (the game's):** +pitch input = pull (nose up), +roll = roll left, +yaw = turn left; axes +Y up, -Z forward, +X right. `aoa > 0` = nose above the flight path.
- `Vref = deadstick.glide_frac_path * top_mps` (0.3 x 300 = 90 m/s for the Drawbridge).
- Step is 1/60 s in the lab.

### Step code (JavaScript, three.js vectors; `ds(k, d)` reads the `deadstick` block, `fr` is the `free` block, `S` = craft state: `q` attitude, `vel`, `pos`, `yawV / pitchV / rollV` rad/s, `jam` = "left" | "right")

```js
function tickDeadFree(dt, inp) {
  const s = S.ds, tu = CFG.craft.tuning, top = CFG.craft.top_mps, fr = CFG.free, G = 9.8;
  s.t += dt;
  const yawRate = tu.yawRate * ds('turn_x', 0.5), pitchRate = tu.pitchRate * ds('pitch_x', 0.8), rollRate = tu.rollRate * ds('roll_x', 0.5);
  const acc = tu.angularAcceleration * (fr.acc_x ?? 1);
  let yawIn = inp.yaw, rollIn = inp.roll;
  const jx = ds('jam_x', 0.15), bias = ds('jam_bias_dps', 6) * D2R;
  if (S.jam === 'left') { if (rollIn > 0) rollIn *= jx; if (yawIn > 0) yawIn *= jx; }
  else { if (rollIn < 0) rollIn *= jx; if (yawIn < 0) yawIn *= jx; }
  const biasSign = S.jam === 'left' ? 1 : -1;
  const vref = Math.max(1, ds('glide_frac_path', 0.3) * top);
  const axes = () => ({ f: FWD.clone().applyQuaternion(S.q), u: UP.clone().applyQuaternion(S.q), r: RIGHT.clone().applyQuaternion(S.q) });
  let V = S.vel.length(), vh = V > 0.01 ? S.vel.clone().divideScalar(V) : FWD.clone().applyQuaternion(S.q);
  let ax = axes();
  let aoa = Math.atan2(-vh.dot(ax.u), vh.dot(ax.f));
  const slip = Math.atan2(vh.dot(ax.r), vh.dot(ax.f));
  const wv = fr.weathervane * clamp((V / vref) ** 2, 0, 2);   // 0 by default: the hull does not turn itself
  S.pitchV = moveToward(S.pitchV, inp.pitch * pitchRate - wv * aoa, acc * dt);
  S.yawV = moveToward(S.yawV, yawIn * yawRate + biasSign * bias * 0.5 - wv * slip, acc * dt);
  // lopsided lift: with one engine dead, the harder you pull (the more lift), the more it rolls toward the dead side
  const a0 = aoa / (fr.stall_deg * D2R);
  const cl0 = clamp(Math.abs(a0) > 1 ? Math.max(fr.stall_cl ?? 0.2, 1 - (Math.abs(a0) - 1) * 2.5) : a0, 0, 1);
  const liftRoll = (fr.lift_roll_dps ?? 0) * D2R * cl0;
  s.liftRoll = liftRoll * R2D;
  S.rollV = moveToward(S.rollV, rollIn * rollRate + biasSign * (bias + liftRoll), acc * dt);
  const tt = s.t, ph = 1.37, br = ds('buffet_roll_dps', 14) * D2R, bp = ds('buffet_pitch_dps', 3) * D2R;
  S.rollV += br * (Math.sin(tt * 1.7 + ph) + 0.6 * Math.sin(tt * 3.3 + ph * 2)) * dt * 3;
  S.pitchV += bp * Math.sin(tt * 2.3 + ph) * dt * 3;
  turn(UP, S.yawV * dt); turn(RIGHT, S.pitchV * dt); turn(BACK, S.rollV * dt);
  ax = axes();
  aoa = Math.atan2(-vh.dot(ax.u), vh.dot(ax.f));
  const a = aoa / (fr.stall_deg * D2R), stalled = Math.abs(a) > 1;
  const CL = stalled ? Math.sign(a) * Math.max(fr.stall_cl ?? 0.2, 1 - (Math.abs(a) - 1) * 2.5) : a;
  const q2 = Math.min(6, (V / vref) ** 2);
  const ldir = ax.u.clone().addScaledVector(vh, -ax.u.dot(vh));
  if (ldir.lengthSq() > 1e-6) ldir.normalize();
  const L = fr.lift_g * G * q2 * CL, Dg = G * q2 * (fr.drag_g + fr.induced * CL * CL + (stalled ? fr.stall_drag_g : 0));
  S.vel.y -= G * dt;
  S.vel.addScaledVector(ldir, L * dt).addScaledVector(vh, -Dg * dt).addScaledVector(ax.r, -S.vel.dot(ax.r) * Math.min(1, fr.side_k * dt));
  S.pos.addScaledVector(S.vel, dt);
  s.v = Math.hypot(S.vel.x, S.vel.z); s.s = Math.max(0, -S.vel.y); s.aoa = aoa * R2D; s.stalled = stalled;
  s.phase = stalled ? 'stalled' : 'free fall';
  if (stalled) s.stall_t += dt;
  s.agl = S.pos.y - heightAt(S.pos.x, S.pos.z);
}
```

Helpers it uses: `moveToward(a, b, d)` = Godot `move_toward`; `turn(axis, ang)` = `q = q * Quaternion(axis, ang)` (a LOCAL rotation, as deadstick.gd `_turn`); `clamp`; `D2R` / `R2D`.
Input mapping in the lab: `inp.pitch` S = +1 (pull), W = -1; `inp.roll` A = +1, D = -1; `inp.yaw` Q = +1, E = -1, plus mouse via `yawPending * 2.5` as deadstick.gd.

### Parameter schema (suggested `data/v68/freefall.json`; values = the lab's `crash_lab.json` right now)

```json
{
 "free": {
  "lift_g": 4.5,
  "stall_deg": 18,
  "drag_g": 1.4,
  "induced": 1.5,
  "stall_drag_g": 0.6,
  "side_k": 1.5,
  "weathervane": 0.0,
  "stall_cl": 0.1,
  "acc_x": 3.0,
  "lift_roll_dps": 30.0
 },
 "deadstick_kept": {
  "turn_x": 0.5,
  "pitch_x": 1.6,
  "roll_x": 0.5,
  "jam_x": 0.15,
  "jam_bias_dps": 6.0,
  "buffet_roll_dps": 14.0,
  "buffet_pitch_dps": 3.0,
  "glide_frac_path": 0.3
 },
 "craft": {
  "top_mps": 300,
  "tuning": {
   "yawRate": 0.34,
   "pitchRate": 0.3,
   "rollRate": 1.2,
   "angularAcceleration": 0.5
  }
 },
 "touchdown": {
  "belly": {
   "sink_mps": 12.0,
   "tilt_deg": 15.0,
   "ground_frac": 0.4
  },
  "hard": {
   "sink_mps": 25.0,
   "tilt_deg": 35.0,
   "ground_frac": 0.7
  }
 }
}
```

| key | meaning | unit |
|---|---|---|
| free.lift_g | lift at Vref with CL = 1 (full pull at the stall angle) | g |
| free.lift_roll_dps | roll-rate pull toward the dead side per unit CL (0..1, positive CL only, read from the OLD attitude before the rate update); added to jam_bias_dps on the roll target | deg/s |
| free.stall_deg | AoA where CL reaches 1 and the stall starts | deg |
| free.stall_cl | CL floor once stalled | share |
| free.drag_g | base drag at Vref | g |
| free.induced | extra drag at Vref when CL = 1 (scales with CL squared) | g |
| free.stall_drag_g | extra drag at Vref while stalled | g |
| free.side_k | sideslip velocity decay rate | 1/s |
| free.weathervane | nose-into-airflow rate per rad of AoA / slip at Vref (0 = off, Costa's default) | 1/s |
| free.acc_x | multiplier on tuning.angularAcceleration for all three axes | x |
| deadstick.turn_x / pitch_x / roll_x | multipliers on tuning yawRate / pitchRate / rollRate | x |
| deadstick.jam_x | stick authority toward the dead side (roll, yaw) | x |
| deadstick.jam_bias_dps | constant roll pull toward the dead side (yaw gets half) | deg/s |
| deadstick.buffet_roll_dps / buffet_pitch_dps | shake amplitudes | deg/s |
| deadstick.glide_frac_path | Vref as a share of top_mps | share |

### Update 18:56Z (Costa OK'd both)
- **Dead-engine roll-off is IN** (`free.lift_roll_dps`, see the step code: `cl0`, `liftRoll`). Roll only, not yaw.
- **Survivable sink raised** (Costa: "if you crash at 20 m/s down speed, that's okay"): touchdown belly.sink_mps 8 -> 12, hard.sink_mps (fatal above) 18 -> 25. Tilt and ground-speed columns unchanged. These are in the schema above under `touchdown`; in the game they live in data/v66/crash.json `touchdown`.
- **CL past 90 degrees AoA (and everywhere past the stall):** `aoa = atan2(-vhat.up, vhat.forward)` runs over the full -180..180. Past the stall, `CL = sign(aoa) * max(stall_cl, 1 - (|aoa|/stall - 1) * 2.5)`, so beyond about 1.36 x stall it is the constant floor `stall_cl` with the sign of the AoA, all the way round, including past 90 degrees and flying backwards. It is never 0 (floor 0.1 today). The lift direction is still the hull's up minus its part along the velocity. Drag past the stall adds `stall_drag_g` and uses that same CL in the induced term. Use this rule in the game so both match.

### Update 19:05Z: throttle lever and thrust after the hit, game controls (lab v6; Costa asked for both)
Costa 18:57Z: "I still have some engines, so I can still give it a little more forward thrust", and the lab must use "actual controls, like we would have in the game".
- **Controls in the lab = the game's jet mapping** (default): mouse = stick through `request_yaw` / `request_pitch` (0.002 rad per pixel, demand clamped +-0.8, consumed by the turn, plus the 0.02 per tick bleed `deadstick.gd` 160-161 already has while disabled), A/D roll, **W/S = throttle lever** at `tuning.throttleRate` 0.55 per second, lever stays where it is left. Hover-craft mapping (W/S pitch, Space / Ctrl thrust) is a second choice in the lab.
- **Game change this needs:** today `deadstick.gd` line 96 sets `c.throttle = 0.0` and line 107 adds `move.y` (W/S) to the pitch input. In the free model the lever must stay live (do not zero it at the hit; W/S keep moving it) and W/S must NOT also pitch on craft that use the jet mapping. Costa has not ruled on the hover-mapped craft; ask before changing those.
- **New keys in `free`:** `thrust_g` 0.25 (forward acceleration in g at full lever from the engines that still run), `thrust_yaw_dps` 8.0 (yaw pull toward the dead side at full thrust, deg/s), `thrust_spool_s` 0.8 (seconds for thrust to follow the lever from 0 to 1).
- **Step code additions** (three lines; `S.lever` = the throttle lever 0..1, `s.thr` = spooled thrust, starts equal to the lever at the hit):
```js
s.thr = moveToward(s.thr, S.lever, dt / Math.max(0.05, fr.thrust_spool_s));
const thrustYaw = fr.thrust_yaw_dps * D2R * s.thr;
S.yawV = moveToward(S.yawV, yawIn * yawRate + biasSign * (bias * 0.5 + thrustYaw) - wv * slip, acc * dt);   // replaces the old yaw line
// ...and with the other forces, after gravity:
S.vel.addScaledVector(ax.f, fr.thrust_g * G * s.thr * dt);   // along the nose
```
- **Measured in the lab** (robot pilot, 400 m, 150 m/s, thrust_g 0.25): lever 0 / 50% / 100% gives longest float 31 / 35 / 39 s; dive-and-flare touchdown sink 15-18 / 15-16 / about 12 m/s. At thrust_g 0.5 held, the float reached 83 s, which is why the default is 0.25.

### Update 21:01Z: Drawbridge uses the HOVER mapping, not the jet one (Costa 20:58Z; lab v7)
Costa: "Up and down with the mouse shouldn't be pitch up and down." The 19:05Z note above picked the jet mapping for the lab; that was wrong for this craft. His 4 Dec hover-craft ruling applies to the Drawbridge while disabled too:
- W/S = pitch (S nose up), A/D = roll, mouse left/right = yaw, mouse up/down = camera only (must NOT feed `pitch_pending`; today `request_pitch` does when `AirDmgV66.disabled`, controller.gd 361-363), hold Alt = free camera pan with no yaw.
- Throttle = Space up / Ctrl down, a lever that stays where it is left (rate `tuning.throttleRate`). The lab uses C for down because a browser cannot take Ctrl. So for hover-mapped craft `deadstick.gd` line 107 keeping W/S on pitch is right; line 96 (throttle zeroed) is what changes.
- The thrust keys and step code from 19:05Z are unchanged. Thrust pushes along the nose.

### Update 21:04Z: Costa re-ruled the controls (21:02Z; lab v8). THIS WINS over the 21:01Z note.
Costa: "let's make W and S throttle, A and D roll. Mouse can be yaw and pitch. So forward and back is pitch, left and right is yaw." (after hearing that Battlefront and Battlefield both put throttle on W/S and pitch on the mouse)
- Disabled Drawbridge: mouse = pitch + yaw (as `request_pitch` / `request_yaw` already do while disabled), A/D roll, W/S = throttle lever that stays live after the hit. So the 19:05Z list is the right one: line 96 (throttle zeroed) and line 107 (W/S added to pitch) both change.
- SCOPE NOT CONFIRMED: asked Costa whether this replaces the 4 Dec hover keys for the Drawbridge everywhere or only in fast flight and the crash. Until he answers, apply it to fast flight + the crash only, behind the switch.

### Update 21:20Z: physics pass (Costa 21:11Z: "make sure it lines up with real physics"; lab v9). Numbers changed, two new keys.
Costa saw a full-throttle dive stuck at 60-80 m/s. Cause: parasitic drag_g 1.4 (terminal dive speed about 76 m/s, and 300 m/s would have needed about 15 g of thrust). Fixed by making drag consistent with the craft:
- `drag_g` 1.4 -> **0.2** = healthy airframe drag in g at `vref_mps`. Rule: healthy full thrust = drag_g x (top_mps / vref_mps)^2 = 1.25 g at 225 m/s.
- NEW `damage_drag_g` **0.1**: extra parasitic drag from the dead engine and torn hull. Added to drag_g in the drag line.
- `induced` 1.5 -> **4.5**: drag due to lift at full pull. This is now what stops long floats (stub wings), not parasitic drag.
- NEW `vref_mps` **90**: the speed the lift/drag numbers are quoted at. Replaces `glide_frac_path x top_mps` in the free model so a top-speed change does not rescale lift.
- NEW `q_cap` **12** (was a hard-coded 6): cap on (V/vref)^2.
- `thrust_g` 0.25 -> **0.15** (about 12% of healthy thrust). At 0.25 with honest drag, nose level + full throttle was a 52 s survivable descent.
- `craft.top_mps` 300 -> **225** (coordinator: Costa's later speed ruling, dropship 225, supersedes the 26 Nov crash.json 300).
- Changed step lines:
```js
const vref = Math.max(1, fr.vref_mps);
const q2 = Math.min(fr.q_cap, (V / vref) ** 2);
Dg = G * q2 * (fr.drag_g + fr.damage_drag_g + fr.induced * CL * CL + (stalled ? fr.stall_drag_g : 0));
```
- HUD speed must be airspeed (|velocity|), not ground speed.
- Measured (robot holding heading, 400 m, 150 m/s): longest float 31 s throttle 0 / 36 s full; nose level throttle 0 fatal at 31 s, full throttle fatal at 40 s; dive 40 deg + pull at 170 m = belly, sink 7-9. Dive speeds from 4000 m at full throttle: 30 deg 135, 45 deg 157, 60 deg 170 m/s.
- Known non-physical parts left for Costa to rule on: weathervane 0 (nose never aligns with airflow), control rates independent of airspeed, constant jam bias, side_k constant.

### Update 21:28Z: stick softens when slow (Costa 21:20Z: "I like the stick softening when slow"; lab v10)
- NEW keys in `free`: `soft_full_mps` 90 (speed at and above which the stick has full power), `soft_min` 0.3 (share of stick power left at zero speed).
- Step code: `soft = soft_min + (1 - soft_min) * min(1, (V / soft_full_mps)^2)`; multiply ONLY the pilot's part of each rate target by it: `inp.pitch * pitchRate * soft`, `yawIn * yawRate * soft`, `rollIn * rollRate * soft`. The jam bias and thrust yaw are not scaled (Costa: the constant pull to the dead side stays).
- Lift roll-off now follows the real lift: `liftRoll = lift_roll_dps * cl0 * min(1, (V / vref)^2)`.
- Measured (robot, 400 m, 150 m/s): longest float 26 s throttle 0 / 31 s full; dive 40 deg + pull at 170 m still a belly landing, sink 9.
- Weathervane (`free.weathervane`, still 0): Costa likes the idea and is trying the slider; no default change yet.

### Update 21:27Z: sideways skid no longer burns speed (Costa 21:24Z "my speed still tanks down to like 80"; lab v11)
Finding: the old side-force line (`vel -= r * (vel.r) * min(1, side_k*dt)`) removed the skid's energy outright. With the constant yaw toward the dead side that cost about 0.25 g at 100 m/s, more than the thrust gave, so full throttle was slower than no throttle.
- NEW `side_loss` 0.25: share of the skid's energy that is really lost at small skid angles (rises to 1 when flying fully sideways). `thrust_yaw_dps` 8 -> 4.
- Step code (replaces the side_k term at the end of the velocity line):
```js
const sp0 = S.vel.length(), lat = S.vel.dot(ax.r);
S.vel.addScaledVector(ax.r, -lat * Math.min(1, fr.side_k * dt));
const sp1 = S.vel.length();
if (sp0 > 0.01 && sp1 > 0.01) {
  const sl = clamp(lat / sp0, -1, 1), loss = fr.side_loss + (1 - fr.side_loss) * sl * sl;
  S.vel.multiplyScalar(Math.sqrt(Math.max(0, sp0 * sp0 - loss * (sp0 * sp0 - sp1 * sp1))) / sp1);
}
```
- Measured from the hit at 150 m/s, hands off the yaw: nose level full throttle 125 / 108 / 94 / 82 m/s at 4 / 8 / 12 / 16 s (throttle 0: 121 / 100 / 83 / 68); 20 deg down full throttle settles near 110 (throttle 0: 96). Level flight cannot hold speed on 0.15 g of thrust; that is intended.

### Update 21:36Z: heavy-ship numbers + weathervane ON (Costa 21:26Z: a massive vehicle 30 deg down "should be going up to like 200"; lab v12/v13). CURRENT NUMBERS, supersede 21:20Z.
- `drag_g` 0.08, `damage_drag_g` 0.02 (total 0.10 g at vref 90: unpowered 30 deg dive tops out near 200 m/s). `lift_g` 4.5 -> **2.0**, `induced` 4.5 -> **2.5** (best lift-to-drag about 2: lift is expensive, which is what stops long floats). `thrust_g` 0.15, `side_loss` 0.25, `thrust_yaw_dps` 4, `soft_full_mps` 90, `soft_min` 0.3 unchanged.
- `weathervane` 0 -> **1.0** (Costa 21:20Z likes it): `wv = weathervane * clamp((V/vref)^2, 0, 2)`; pitch target `- wv * aoa`, yaw target `- wv * slip` (already in the step code). Without it a full-rate pitch at 150 m/s asks for about 7 g, stalls the wing and dumps speed.
- HUD line in this mode shows nose angle, flight path angle and nose-vs-path (Costa read "angle of attack 0" in a dive as a bug).
- Measured (robot, heading held, full throttle, weathervane 1): from 4000 m, 45 deg dive 201 m/s at 20 s, 60 deg 214 m/s; 30 deg dive after 8 s level 154 m/s at 20 s and rising. From 400 m / 150 m/s: longest float 26 s fatal; nose level 33 s hard (sink 20); dive 30 deg + pull at 240 m = belly, sink 11.

### Update 21:50Z: COSTA'S TUNING + healthy flight on the same physics (lab v15, rev 15). CURRENT. Read this section first.
Costa 21:44Z: "This is what I'm liking for the drawbridge right now. It feels like a good weight to it. I like the crashing mechanics." His numbers are now the defaults in crash_lab.json (rev 15): deadstick.pitch_x 1.15; free.induced 3.2, acc_x 1, lift_roll_dps 40, thrust_g 0.4, thrust_yaw_dps 6, soft_full_mps 110. Everything else as the 21:36Z section (lift_g 2.0, drag_g 0.08, damage_drag_g 0.02, weathervane 1.0, side_loss 0.25, soft_min 0.3, vref_mps 90, q_cap 12).

NEW RULING for normal (healthy) flight, same message: "you shouldn't be able to fully stop while you're in the flight mode ... There should be a stall speed, even when you have all your engines. Even for VTOL ships, like you need to specifically be in the VTOL mode, not to stall." and "gravity is a thing. So you gain a lot more speed going down, and then if you're flying straight up, you start losing speed slowly until you stall. And then you like turn around jet style."
- Lab: before the hit the craft now runs the SAME step (`tickDeadFree(dt, inp, healthy=true)`), with these differences: no jam (full yaw/roll rates, `healthy.turn_x` / `roll_x` 1.0), no jam bias, no thrust yaw, no lift roll-off, no buffet, no damage drag; thrust at full lever = `healthyThrustG()` = drag of level 1 g flight at craft.top_mps (0.63 g with these numbers), so full throttle tops out at top speed; pitch weathervane acts only on the part of the angle of attack beyond the stall (`healthy.weathervane_past_stall_only`), so the nose holds where the stick left it until the wing stalls (keeps the 30 Nov "strictly on input" rule). Yaw weathervane is unchanged.
- Measured: hands off at 185 m/s holds level; full throttle level 217 m/s after 60 s (heading to 225); throttle 0 level: stalls at about 57 m/s after ~26 s, nose drops, recovers speed; 30 deg dive full throttle 282 m/s; hard pull to vertical at 185 m/s stalls in ~5 s.
- For the game this is a much bigger change than the crash port (it replaces tick_plane's throttle-sets-speed model for flight mode). NOT scoped or scheduled; needs Costa's go and a switch. VTOL/hover mode is exempt from the stall; the lab has no VTOL mode.

### Update 22:55Z: healthy stall recovery (lab v16, rev still 15: no tuning numbers changed)
Costa 22:51Z: stalled before the hit and could not get speed back. Cause: `weathervane_past_stall_only` left the nose hanging at the stall edge (highest drag). Fix: NEW `healthy.stall_swing` true and `healthy.stall_swing_until` 0.35: once |aoa| exceeds the stall, the pitch weathervane uses the FULL aoa (nose swings onto the fall) until |aoa| drops below 0.35 x stall, then goes back to holding the stick's attitude.
```js
if (Math.abs(aoa) > stallR) s.swing = true; else if (Math.abs(aoa) < stallR * hl.stall_swing_until) s.swing = false;
const aoaPull = healthy && hl.weathervane_past_stall_only ? (hl.stall_swing && s.swing ? aoa : Math.sign(aoa) * Math.max(0, Math.abs(aoa) - stallR)) : aoa;
```
Measured height lost from stall to level flight (rev 15 numbers): healthy hands off then gentle pull at 150 m/s about 1,100 m; healthy push then pull at 160 m/s about 440 m; after the hit at full throttle about 3,200 m.

### Still open (do not hard-code)
- Numbers will change again today. Read them from the data file, never inline them.

