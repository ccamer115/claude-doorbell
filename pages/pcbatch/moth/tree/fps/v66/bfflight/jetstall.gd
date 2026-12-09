## V66 lane 3 BFFLIGHT (jetstall_v66, J-20261128-92): jets stall and fall. Everything here is fiction (a video game).
## Costa 1 Dec 01:38Z (via Claude1): "REMOVE the jet minimum speed. Jets must stall and fall if the player doesn't keep speed": lift falls off below
## stall speed, the nose drops under gravity, the player recovers by diving for speed, and nothing recovers the craft for him (the standing flight rule:
## "The jet should fly strictly based on user input").
## Before: minspeed_v571's floor (0.40 x the craft's top speed for a fighter, 0.41 a bomber) held every flying jet at or over that speed whatever the
## throttle said (controller.gd: desired_speed = max(desired, player_floor)), and the jet flew along its nose with no weight, so it never fell.
## With the switch on, for a jet (plane mode, out of space, not a dropship class, not a hover craft or a dropmode craft):
##   - no floor: the throttle alone sets the speed it asks for (braking in flight slows toward 0, not toward the floor);
##   - the stall speed is the old floor's number (0.40 / 0.41 x top). Lift = (speed / stall)^2, capped at 1. What lift does not carry, gravity pulls:
##     a sink speed builds at g x (1 - lift) and is carried off again at sink_recover_mps2 x lift once the wings fly (no instant snap back);
##   - the nose drops toward the way the craft is falling at nose_drop x (1 - lift) rad/s (weathervaning), never past nose_floor_deg down;
##   - along the flight path gravity trades height for speed: diving gains speed, climbing loses it (g x path_k x -sin(pitch));
##   - nothing levels, throttles or pulls up for the player. Off: the controller exactly as before.
## Hooked into fps/actors/dropship/controller.gd tick_plane() by tools/patch_jetstall_v66.py (the floor in 2 places, 1 call after the hull's travel).
extends RefCounted

const L := preload("res://fps/v66/bfflight/loader.gd")
const SliceFlight := preload("res://sim/merge021/slice_flight_v571.gd")

static var stats := {"ticks": 0, "stalled_ticks": 0}


static func on() -> bool:
	return L.flag("jetstall_v66") and L.control != "jetstall_clamp"   # jetstall_clamp (red control): the old floor holds the speed


static func _cfg() -> Dictionary:
	return L.section("jetstall")


static func applies(c) -> bool:
	if not on() or c == null or not c.plane_mode() or bool(c.get("in_space")) or (c.get("dropmode_v65") != null and not load("res://fps/v68/nohandover/nohandover.gd").flies_jet(c)):   # V68 NOHANDOVER: a jet with HOVER/FLIGHT stalls in FLIGHT only
		return false
	var id := String(c.get("actor_id"))
	if SliceFlight.class_of(id) == "dropship":
		return false
	if load("res://fps/v66/craftw1/loader.gd").hover(id):
		return false
	return true


## V68 JETSTALL NODOUBLE (jetstall_nodouble_v68, Claude2 7 Dec; Claude1 14:14Z GO on option A): tick() sets velocity = nose x plane_speed + DOWN x sink;
## after the move the controller re-reads plane_speed = velocity . nose, which folded sink x sin(nose-down) into the airspeed EVERY TICK (and added the
## sink again on the next): a stalled jet's dive gained 158-297 m/s2 (measured, Banshee, 60 Hz), growing with the tick rate. On: the sink's share of the
## re-read is taken back out, so along the path only gravity x path_k x sin(pitch) per second changes the speed (dive gains, climb loses). Off: as before.
static func nodouble() -> bool:
	return L.flag("jetstall_nodouble_v68")


static func airspeed_after(c, along: float) -> float:
	if not nodouble() or not applies(c) or String(c.flight_state) != "flight" or not (c as Object).has_meta("jetstall_v66"):
		return along
	var sink := float((c as Object).get_meta("jetstall_v66"))
	var fwd: Vector3 = -(c as Node3D).global_basis.orthonormalized().z
	return maxf(0.0, along - sink * Vector3.DOWN.dot(fwd))


## V68 JETSTALL ONEGEE (jetstall_onegee_v68, Claude2 9 Dec 2026, MOTH; Claude1 04:18Z gate "a 40 m drop dives at real gravity rates"). With fix A on,
## a stalled jet still fell at 1.33 g (measured, Banshee, 60 and 30 Hz): gravity was counted twice, once along the path (tick: plane_speed gains
## g x path_k x sin(pitch down), and the nose carries that speed down) and once as the sink (g x (1 - lift), straight down). On: the sink builds only
## from the share of gravity the path does not already take, g x (1 - lift) x (1 - path_k x sin^2(pitch)), so with no lift the craft falls at g
## (the path's own share is unchanged: a dive still gains speed as before; level, the sink is exactly as before). Off: as before.
static func onegee() -> bool:
	return L.flag("jetstall_onegee_v68")


## V68 JETSTALL CRAFTSTALL (jetstall_craftstall_v68, Claude2 9 Dec 2026, MOTH; Claude1 05:25Z option A). The stall speed was always 0.40 x the FLIGHT
## tuning's top (Banshee: 146 m/s at top 365, 180 at the desert row's 450), far over its HOVER top (55, boost 66), so Z from HOVER was a deep stall
## nothing recovered (measured: not from 400 m). On: a craft named in values.jetstall.stall_mps_by_craft stalls at that speed (m/s) instead (the Moth
## and the space Moth: 44, a feel number Costa rules on after flying it); every other jet keeps its 0.40 x top. Off: as before.
static func craftstall() -> bool:
	return L.flag("jetstall_craftstall_v68")


## OLDMODEL put-back (jetstall_nodouble_v68): off whatever file/env say; reset reads them again.
static func force_v66() -> void:
	L.force("jetstall_nodouble_v68", false)
	L.force("jetstall_onegee_v68", false)   # V68 JETSTALL ONEGEE
	L.force("jetstall_craftstall_v68", false)   # V68 JETSTALL CRAFTSTALL


static func reset() -> void:
	L.reset()


## The controller's minimum speed: none for a jet with the switch on, the old floor otherwise.
static func floor_of(c, old_floor: float) -> float:
	return 0.0 if applies(c) else old_floor


## The stall speed (m/s): the old floor's share of the craft's top speed (the number the floor used, whatever minspeed_v571 says).
static func stall_mps(c) -> float:
	var id := String(c.get("actor_id"))
	if craftstall() and _cfg().get("stall_mps_by_craft") is Dictionary and (_cfg().stall_mps_by_craft as Dictionary).has(id):   # V68 JETSTALL CRAFTSTALL
		return maxf(1.0, float(_cfg().stall_mps_by_craft[id]))
	var frac := float(_cfg().get("stall_frac", {}).get(SliceFlight.class_of(id), -1.0)) if _cfg().get("stall_frac") is Dictionary else -1.0
	if frac < 0.0:
		frac = SliceFlight.num("floor_frac", SliceFlight.class_of(id), 0.4)
	return maxf(1.0, frac * float(c.tuning.get("maximum", 80.0)))


static func lift(c) -> float:
	var s: float = maxf(0.0, float(c.plane_speed)) / stall_mps(c)
	return clampf(s * s, 0.0, 1.0)


## After the controller set velocity along the nose (state "flight" only): gravity along the path, the sink the wings no longer carry, the nose drop.
static func tick(c, dt: float) -> void:
	if not applies(c):
		if c.has_meta("jetstall_v66"):
			c.remove_meta("jetstall_v66")
		return
	if String(c.flight_state) != "flight":
		c.set_meta("jetstall_v66", 0.0)
		return
	stats.ticks = int(stats.ticks) + 1
	var cfg := _cfg()
	var g: float = float(cfg.get("gravity_mps2", 9.8))
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	var fwd: Vector3 = -b.z
	# along the path: a dive gains speed, a climb bleeds it (the throttle's own pull toward its speed is the controller's, already applied)
	c.plane_speed = maxf(0.0, float(c.plane_speed) - g * float(cfg.get("path_k", 1.0)) * fwd.y * dt)
	var lf := lift(c)
	var sink: float = float(c.get_meta("jetstall_v66", 0.0))
	sink += g * (1.0 - lf) * (maxf(0.0, 1.0 - float(cfg.get("path_k", 1.0)) * fwd.y * fwd.y) if onegee() else 1.0) * dt   # V68 JETSTALL ONEGEE (jetstall_onegee_v68): the path's share of gravity is not sunk again
	sink = move_toward(sink, 0.0, float(cfg.get("sink_recover_mps2", 6.0)) * lf * dt)
	sink = clampf(sink, 0.0, float(cfg.get("sink_max_mps", 60.0)))
	c.set_meta("jetstall_v66", sink)
	if lf < 1.0:
		stats.stalled_ticks = int(stats.stalled_ticks) + 1
	c.velocity = fwd * float(c.plane_speed) + Vector3.DOWN * sink
	# the nose drops toward the ground while the wings do not carry the craft (about the world axis that turns the nose straight down, whatever the
	# bank, so an inverted craft's nose drops too; never past nose_floor_deg down; the roll is left as it is)
	var pitch_deg := rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
	var floor_deg: float = -float(cfg.get("nose_floor_deg", 70.0))
	var axis_w: Vector3 = fwd.cross(Vector3.DOWN)
	if lf < 1.0 and pitch_deg > floor_deg and axis_w.length() > 0.01:
		var rate: float = float(cfg.get("nose_drop_rad_s", 0.8)) * (1.0 - lf)
		c.rotate_local_safe((b.inverse() * axis_w.normalized()).normalized(), minf(rate * dt, deg_to_rad(pitch_deg - floor_deg)))
