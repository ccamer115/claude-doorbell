## V69 HOVERWEIGHT logic rig: flies the model alone (no game) with a robot pilot and prints measured feel numbers + PASS/FAIL per check.
## godot --headless --path <tree> -s res://tests/v69hoverweight/hw_logic.gd -- --craft=pelican [--control=snappy|tiltcomp|nocap|brake]
extends SceneTree

const HW := preload("res://fps/v69/hoverweight/hoverweight.gd")
const DT := 1.0 / 60.0

class Craft extends Node3D:
	var actor_id := "pelican"
	var velocity := Vector3.ZERO
	var pitch_velocity := 0.0
	var yaw_velocity := 0.0
	var roll_velocity := 0.0
	var contact_count := 0
	var boost_active := false
	var tuning := {}

var c: Craft
var s := {}
var fails := 0
var frame_fix := 0

func nose() -> float:
	return rad_to_deg(asin(clampf(-c.global_basis.z.y, -1.0, 1.0)))

func vh() -> float:
	return Vector2(c.velocity.x, c.velocity.z).length()

func fresh(v := Vector3.ZERO, nose_deg := 0.0) -> void:
	c.global_transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(nose_deg)), Vector3(0, 500, 0))
	c.velocity = v; c.pitch_velocity = 0.0; c.yaw_velocity = 0.0; c.roll_velocity = 0.0
	s = {"hw": {"coll": 1.0, "rear": 0.0, "frame": Engine.get_physics_frames()}}

## one tick: move = (A/D, W/S) as the game's cmd.move; col = Space(+1)/Ctrl(-1)
func tick(move: Vector2, col: float, boost := false) -> void:
	(s.hw as Dictionary)["frame"] = Engine.get_physics_frames()
	var cmd := {"move": move, "boost": boost}
	var prev := Vector3(c.pitch_velocity, c.yaw_velocity, c.roll_velocity)
	HW.rates(c, s, cmd, DT, prev)
	c.rotate_object_local(Vector3.RIGHT, c.pitch_velocity * DT)
	c.rotate_object_local(Vector3.BACK, c.roll_velocity * DT)
	c.rotate_object_local(Vector3.UP, c.yaw_velocity * DT)
	c.velocity = HW.velocity(c, s, c.velocity, DT, col, cmd)
	c.global_position += c.velocity * DT

## robot: steer the nose to a target angle with W/S (bang-bang with a stop-ahead), lift key by a rule
func fly_nose(target: float, col: float, secs: float, hold_height := false, boost := false) -> void:
	var r := HW.row(c.actor_id)
	var acc := float(r.pitch_acc_dps2)
	for i in int(secs / DT):
		var pv := rad_to_deg(c.pitch_velocity)
		var err := target - (nose() + pv * absf(pv) / (2.0 * acc))
		var my := 0.0 if absf(err) < 0.3 else (1.0 if err > 0.0 else -1.0)
		var cl := col
		if hold_height:
			cl = 1.0 if c.velocity.y < -0.2 else (-1.0 if c.velocity.y > 0.2 else 0.0)
		tick(Vector2(0, my), cl, boost)

func check(name: String, ok: bool, text: String) -> void:
	if not ok:
		fails += 1
	print("HW ", "PASS" if ok else "FAIL", " ", name, ": ", text)

var _ran := false
func _process(_d: float) -> bool:
	if not _ran:
		_ran = true
		_run()
	return false

func _run() -> void:
	var craft := "pelican"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--craft="): craft = a.substr(8)
		if a.begins_with("--control="): HW.control = a.substr(10)
	OS.set_environment("REACH_HOVERWEIGHT_V69", "on")
	HW.reset(); HW.force_fc = true
	c = Craft.new(); c.actor_id = craft; root.add_child(c)
	var r := HW.row(craft)
	if r.is_empty():
		print("HW FAIL no row for ", craft); quit(1); return
	var top := float(r.top_mps); var tilt := float(r.top_tilt_deg)
	print("HW craft=", craft, " control='", HW.control, "' row=", r)
	# 1 pitch response: W held from level
	fresh(); var t15 := -1.0; var t30 := -1.0
	for i in 600:
		tick(Vector2(0, -1), 0.0)
		if t15 < 0 and nose() <= -15.0: t15 = (i + 1) * DT
		if t30 < 0 and nose() <= -30.0: t30 = (i + 1) * DT; break
	var ideal := 30.0 / float(r.pitch_dps) + float(r.pitch_dps) / float(r.pitch_acc_dps2) / 2.0
	check("pitch_lazy", absf(t30 - ideal) < 0.15, "W held: 15 deg in %.2f s, 30 deg in %.2f s (row says %.2f)" % [t15, t30, ideal])
	# 2 hands off, level: holds height with no autopilot
	fresh(); var y0 := c.global_position.y
	for i in 600: tick(Vector2.ZERO, 0.0)
	check("level_holds", absf(c.global_position.y - y0) < 0.5, "10 s hands off level: height change %.2f m" % (c.global_position.y - y0))
	# 3 climb on Space
	fresh()
	for i in 900: tick(Vector2.ZERO, 1.0)
	check("climb_cap", absf(c.velocity.y - float(r.climb_mps)) < 0.15 * float(r.climb_mps), "Space 15 s: climbing %.1f m/s (row %.1f)" % [c.velocity.y, float(r.climb_mps)])
	# 4 tilt costs height: hands off at 20 deg nose down for 5 s
	fresh(); y0 = c.global_position.y
	fly_nose(-20.0, 0.0, 6.0)
	var drop20 := y0 - c.global_position.y
	check("tilt_sinks", drop20 > 3.0, "20 deg nose down, no Space, 6 s: lost %.1f m, sinking %.1f m/s, speed %.1f" % [drop20, -c.velocity.y, vh()])
	# 5 past the holding tilt it sinks even with Space held
	var hold_deg := rad_to_deg(acos(1.0 / float(r.max_lift_g)))
	fresh(); fly_nose(-(hold_deg + 15.0), 1.0, 12.0)
	check("steep_sinks", c.velocity.y < -2.0, "%.0f deg nose down (holding limit %.0f) with Space held 12 s: sinking %.1f m/s" % [hold_deg + 15.0, hold_deg, -c.velocity.y])
	# 6 cruise: top tilt, robot holds height on Space/Ctrl
	fresh(); fly_nose(-tilt, 0.0, 60.0, true)
	var cruise := vh()
	check("cruise_top", absf(cruise - top) < top * 0.08, "%.0f deg held level 60 s: %.1f m/s (row top %.0f)" % [tilt, cruise, top])
	var t_top := 0.0
	fresh()
	for i in 3600:
		fly_nose(-tilt, 0.0, DT, true)
		if vh() >= 0.75 * top: t_top = (i + 1) * DT; break
	print("HW INFO spool_up: rest to %.0f m/s (75%% of top) at %.0f deg tilt takes %.1f s" % [0.75 * top, tilt, t_top])
	# 7 coast: from 75 % of top, level out hands off
	fresh(Vector3(0, 0, -0.75 * top), -tilt)
	var p0 := c.global_position
	fly_nose(0.0, 0.0, 10.0, true)
	var coast10 := vh()
	check("coasts", coast10 > 0.3 * top, "from %.0f m/s, levelled, hands off 10 s: still %.1f m/s after %.0f m" % [0.75 * top, coast10, Vector2(c.global_position.x - p0.x, c.global_position.z - p0.z).length()])
	# 8 stop: from 75 % of top, tilt back to the top tilt and hold height until under 2 m/s
	fresh(Vector3(0, 0, -0.75 * top), -tilt)
	p0 = c.global_position; var ts := 0.0
	while ts < 120.0 and (vh() > 2.0 or ts < 1.0):
		fly_nose(tilt if c.velocity.z < -6.0 else 0.0, 0.0, DT, true); ts += DT
	var dist := Vector2(c.global_position.x - p0.x, c.global_position.z - p0.z).length()
	check("slow_stop", ts > 3.0 and ts < 60.0, "stop from %.0f m/s by tilting back %.0f deg: %.1f s, %.0f m, height change %.1f m" % [0.75 * top, tilt, ts, dist, c.global_position.y - p0.y])
	# 9 hover cannot out-run its top: steep tilt + Space, level speed never passes ~top
	fresh(Vector3(0, 0, -top), -tilt); var vmax := 0.0
	for i in 1800:
		fly_nose(-(hold_deg - 2.0), 1.0, DT, false, true); vmax = maxf(vmax, vh())
	var rear := float(r.get("rear_thrust_g", 0.0))
	check("no_runaway", vmax < top * 1.12, "max tilt that holds height + Space + Shift for 30 s: top speed seen %.1f m/s (hover top %.0f)" % [vmax, top])
	# 10 momentum out of FLIGHT bleeds gently, and is not braked hard
	fresh(Vector3(0, 0, -3.0 * top)); 
	for i in 300: tick(Vector2.ZERO, 0.0)
	var lost := 3.0 * top - vh()
	var want_lost := 9.8 * tan(deg_to_rad(tilt)) * 5.0
	check("momentum_bleeds", absf(lost - want_lost) < want_lost * 0.15, "arriving at %.0f m/s (3x hover top), hands off level 5 s: lost %.1f m/s (%.1f m/s2)" % [3.0 * top, lost, lost / 5.0])
	print("HW RESULT craft=", craft, " control='", HW.control, "' fails=", fails)
	quit(1 if fails > 0 else 0)
