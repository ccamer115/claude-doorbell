## V68 ELEVUP (elevup_v68, 10 Dec 2026). Fiction: a video game. Switch data/v68/elevup.json, env REACH_ELEVUP_V68=on|off wins.
## Costa (V68_2 play): "the MAD tanks don't aim nearly high enough ... they should aim up another 20 degrees, 25 degrees."
## Causes (V68 fold2 tree):
##   - every MAD tank's main gun tops out at guns.pitch_max 0.5 rad (28.6 deg): data/v65/vehicles/{scorpion,rhino,grizzly,cobra,elephant}.json;
##   - the camera stops lower still: the ROVER mouse look clamps the view at 0.3 rad (17.2 deg) above level (demo.gd), the Bull's barrel view
##     (tankcam_v67) and the rover cockpit view (aim_v58) use the same 0.3 cap, and the turret-seat sight (bfcam_v66) 0.5. The crosshair could
##     not go higher than 17 deg, so in play that was the gun's real top.
## With the switch on, for each listed row: the gun's top AND those camera caps go up by the row's degrees (default 22). The AI crew aims through
## the same gun clamp (vehicle_v58._slew_turret via crew_v58.aim_point_for), so AI gunners get the new range too.
## Hooks: vehicle_v58._build_guns (guns), demo.gd ROVER look, tankcam.barrel, aim_v58.drive (rover), bfcam turret_fp (camera caps).
## Off = each hook returns its input unchanged (V68 exactly).
extends RefCounted

const PATH := "res://data/v68/elevup.json"

static var _data = null
static var _on := -1
## tests only: a named defect the gauge must catch ("" = none). "nocam" = gun raised, camera caps not; "nogun" = camera raised, gun not; "nolift" = no keep-height lift.
static var control := ""


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_ELEVUP_V68").to_lower()
		if env == "on" or env == "off":
			_on = 1 if env == "on" else 0
		else:
			_on = 1 if bool((data().get("flags", {}) as Dictionary).get("elevup_v68", false)) else 0
		if control == "":
			control = OS.get_environment("REACH_ELEVUP_CONTROL")
	return _on == 1


## The radians this vehicle's gun and camera gain (0 = not listed, or off).
static func add_rad(v) -> float:
	if not on() or v == null or not is_instance_valid(v):
		return 0.0
	var r = v.get("row")
	if not (r is Dictionary):
		return 0.0
	var rows: Dictionary = (data().get("values", {}) as Dictionary).get("rows", {})
	var id := String((r as Dictionary).get("id", ""))
	if not rows.has(id):
		return 0.0
	return deg_to_rad(float(rows[id]))


## vehicle_v58._build_guns, after the shell table's own pitch_max: the gun's top goes up (a copy: the row's dictionary is the loader's cache).
static func guns(v, g: Dictionary) -> Dictionary:
	var a := add_rad(v)
	if a <= 0.0 or g.is_empty() or control == "nogun":
		return g
	var out := g.duplicate()
	out["pitch_max"] = float(g.get("pitch_max", 0.6)) + a
	v.set_meta("elevup_v68", a)
	return out


## The camera's look-up cap for the vehicle the director (d) follows: base (the V68 number) plus the row's degrees.
static func cam_top(d, base: float) -> float:
	if d == null or control == "nocam":
		return base
	var v = d.get("target")
	if v == null or not (v is Node) or v.get("guns") == null or v.get("turret_node") == null:
		return base
	return base + add_rad(v)


## camera_director.tick, first line after the sample: take off the lift keep_height() put on the arm last frame (the barrel and cockpit views
## place the camera themselves and must not inherit it).
static func arm_reset(d) -> void:
	if d != null and d.has_meta("elevup_lift"):
		d.arm.position = Vector3.ZERO
		d.remove_meta("elevup_lift")


## camera_director.tick, third person, last line: the director's rotation.x swings the SpringArm (+Z) down behind the tank as the view looks up.
## Past the V68 cap (0.3 rad) the arm's origin is lifted by arm x (sin(pitch) - sin(0.3)), so the camera stays as high as at 17 deg and only
## comes in closer, instead of dropping into the sand (measured: 0.36 m above the ground at 39 deg without it, Bull, flat sand).
static func keep_height(d) -> void:
	if d == null or control == "nolift" or not bool((data().get("values", {}) as Dictionary).get("keep_height", true)):
		return
	var v = d.get("target")
	if v == null or not (v is Node) or v.get("guns") == null or v.get("turret_node") == null or add_rad(v) <= 0.0:
		return
	var p: float = float((d as Node3D).rotation.x)
	if p <= 0.3:
		return
	var lift: float = float(d.arm.spring_length) * (sin(p) - sin(0.3))
	d.arm.position = (d as Node3D).global_basis.inverse() * Vector3(0.0, lift, 0.0)
	d.set_meta("elevup_lift", lift)
