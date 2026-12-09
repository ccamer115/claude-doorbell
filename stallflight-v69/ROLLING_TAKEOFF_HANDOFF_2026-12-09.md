# Rolling takeoff for fixed-wing craft: handoff for a fresh thread (9 Dec 2026)

## Costa's ruling (9 Dec 22:05Z)
"For flying vehicles let's make them take off like normal ones, with their landing wheels rolling until they gain the lift they need."
Dropships (craft with a HOVER mode) are handled already: Shift boost to 80 % of stall speed, in `stallflight_v69` v1.3.
Fixed-wing = craft with no HOVER mode (Sabre, Bombard; Trebuchet has no fast-flight mode in the tree, check on V68).

## Why it is its own build
With `stallflight_v69` ON and no lift jets, a fixed-wing craft's Space takeoff (a 4 m hop, Bombard 8 m, nose level) cannot fly:
it leaves the ground at near zero speed and stalls. Measured in the cloud, 9 Dec. So stall flight cannot go ON for fighters until
this exists. Start from `/mnt/project-files/stallflight-v69/stallflight_v69_v1/APPLY.md` and memory note `stallflight-v69`.

## Proposed design (switch `rolltakeoff_v69`, OFF, needs `stallflight_v69`)
1. Ground roll state. On the ground in a fixed-wing craft, W raises the lever and the craft rolls forward on its wheels along the
   ground: thrust from `StallV69.thrust_g`, drag from the same lab numbers, plus a small wheel drag. Mouse yaw steers the nose wheel
   (soft at speed). Q is the wheel brake. No Space hop while this switch is on.
2. Lift-off by physics only (NO FLIGHT ASSISTS). The wings make lift from the same `FreeFallV68.step_velocity` step. The pilot pulls
   the nose up; the craft leaves the ground when lift beats weight, which is about stall speed with the nose up (Sabre 85 m/s,
   Bombard 69 m/s on today's numbers). Hands off, it keeps rolling. Pull too early and it lifts, stalls and drops back.
3. Handover. Once the wheels are off, set the craft into the normal flight state with its velocity; `StallV69.travel` takes it from
   there with no change.
4. Ground following: gear rays keep the hull on the terrain; a bump at speed feeds `gscrape_v68`'s bands rather than a new rule.
5. Where it hooks: `fps/actors/dropship/controller.gd` `tick_plane`, before the `parked` early return (the stall hook sits later, after
   the gscrape/jetstall travel line, so it never runs while parked). One anchored hook, same patcher style as `patch_stallflight_v69.py`.

## Numbers to measure first (cloud trace, no PC needed)
Run length to lift-off per craft at full throttle. With `thrust_static_g` 0.9 the Bombard needs roughly 300 to 400 m and about 9 s;
that needs a flat strip that long at the firebase. If the pad is shorter, the levers are `thrust_static_g` or Shift boost on the roll.

## Calls for Costa (ask with numbers, one card)
- Runway: is there a flat strip at the Desert Firebase long enough, or does the map need one (Astra / map lane)?
- Does Shift boost work during the ground roll (shorter run)?
- Landing: rolling landing on wheels is the natural pair (touch down under a sink limit, roll out, brake). Same build or next?
- Space and the hangar keep the old takeoff (stall flight is desert only). Confirm.

## Probes to write
Cloud logic arms: roll holds the ground hands-off; lift-off only above stall speed and only with a pull; early pull drops back;
lever down stops on the ground; switch off = byte-identical. Reds for each. Then in-game rows on `ri_flight.gd` for Sabre and Bombard.
