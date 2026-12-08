## V58 lane AIM (A1, A2): THE AIM NODE. One per R23 scene (a child of demo.gd, added by the hook in demo._ready). Everything here is fiction (a video game).
##   A1  V toggles a first-person cockpit view and the angled third person (20 deg to the side, 12 deg above: G8) in every flown craft. camera_director.gd calls
##       on_select() when a craft is taken and drive() every frame; drive() owns the camera only in the cockpit view.
##   A2  the aim point where the guns converge; lead circles inside each gun's effective range on the locked target plus the nearest others inside a 30 deg
##       cone ahead, never more than three (G5); middle mouse locks the target under the aim point, again unlocks, on another target switches (G6; R-P572-30);
##       gunner seats zoom with the wheel and get the same aim point and leads.
## Input is handled here, in this node's own _unhandled_input (the keys are listed in fps/v58/aim_keys.gd). The drawing is fps/ui/aim_v58.gd.
## Switches: data/v58/aim.json through fps/v58/loader.gd; all off = V57_2.
extends Node

const L := preload("res://fps/v58/loader.gd")
const Keys := preload("res://fps/v58/aim_keys.gd")
const Core := preload("res://fps/v58/aim_core.gd")
const Layer := preload("res://fps/ui/aim_v58.gd")
const SabreM02 := preload("res://fps/merge02/sabre_m02.gd")
const SimLoader := preload("res://sim/merge02/loader.gd")

var game: Node3D
var layer: CanvasLayer
var frame_layer: CanvasLayer
var ui: Control
var frame_ui: Control
var cam: Camera3D
var view_mode := "angled"            ## "angled" (third person) | "cockpit"
var locked_id := ""
var locked_snapshot := {}            ## the last target dictionary seen for the lock (kept so a lock shows its name while the target is behind)
var zoom_fov := 58.0
var targets: Array = []
var gun := {}                        ## the gun in use: {name, speed, range_m, converge_m, cone_deg}; {} = the seat has none
var muzzle := Transform3D.IDENTITY
var aim_point := Vector3.ZERO
var aim_hit := false
var have_aim := false
var leads: Array = []
var stats := {"toggles": 0, "locks": 0, "unlocks": 0, "switches": 0, "empty_clicks": 0, "zoom_steps": 0, "lock_lost": 0}
var _seat: Object = null
var _hidden_craft: Node = null
var _l3_cache: Object = null
var _l3_searched := false
var _radius_cache := {}


static func flag(name: String) -> bool:
	return L.flag(name)


static func any_on() -> bool:
	for n in ["cockpit_cam_v58", "aim_point_v58", "leads_v58", "target_lock_v58", "seat_zoom_v58"]:
		if L.flag(n):
			return true
	return false


func setup(g: Node3D) -> void:
	game = g
	name = "AimV58"
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	ui = Layer.new()
	layer.add_child(ui)
	frame_layer = CanvasLayer.new()   # the cockpit canopy frame sits UNDER the game HUD (layer 0 < the HUD's 1), the marks over it
	frame_layer.layer = 0
	add_child(frame_layer)
	frame_ui = Layer.new()
	frame_ui.part = "frame"
	frame_layer.add_child(frame_ui)
	zoom_fov = float(L.value("aim", "zoom_fov_default", 58.0))
	if game.get("director") != null:
		game.director.aim_v58 = self


func _exit_tree() -> void:
	_show_craft()


# ---- what the seat is --------------------------------------------------------------------------------------------------------------------------------

func kind() -> String:
	if game == null or game.possession == null:
		return "none"
	var seat = game.possession.seat
	var mode: String = game.possession.mode
	if seat == null or mode == "DEV" or mode == "ON_FOOT":
		return "none"
	if mode == "TURRET":
		return "turret"
	if mode == "DROPSHIP":
		return "craft"
	if mode == "ROVER":
		return "rover"
	return "none"


func seat_id() -> String:
	var seat = game.possession.seat if game != null and game.possession != null else null
	if seat == null:
		return ""
	return String(seat.actor_id) if "actor_id" in seat else String(seat.name)


func cockpit_active() -> bool:
	return L.flag("cockpit_cam_v58") and view_mode == "cockpit" and kind() in ["craft", "rover"]


## True when the aim layer has anything to show in this seat.
func active_aim() -> bool:
	return not game.paused and not gun.is_empty() and kind() in ["craft", "turret"]


func zoom_x() -> float:
	return float(L.value("aim", "zoom_fov_default", 58.0)) / maxf(zoom_fov, 1.0)


func look_scale() -> float:
	## combat.request_look multiplies the mouse by this: a zoomed scope turns slower
	if L.flag("seat_zoom_v58") and kind() == "turret":
		return clampf(zoom_fov / float(L.value("aim", "zoom_fov_default", 58.0)), 0.1, 1.0)
	return 1.0


# ---- input -------------------------------------------------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if game == null or game.paused:
		return
	var k := kind()
	if k == "none":
		return
	if L.flag("cockpit_cam_v58") and k in ["craft", "rover"] and Keys.is_cam_toggle(event):
		toggle_view()
		get_viewport().set_input_as_handled()
		return
	if L.flag("target_lock_v58") and k in ["craft", "turret"] and not gun.is_empty() and Keys.is_lock(event):
		click_lock()
		get_viewport().set_input_as_handled()
		return
	if L.flag("seat_zoom_v58") and k == "turret":
		var w := Keys.wheel(event)
		if w != 0:
			zoom_step(w)
			get_viewport().set_input_as_handled()


func toggle_view() -> void:
	view_mode = "cockpit" if view_mode == "angled" else "angled"
	stats["toggles"] = int(stats["toggles"]) + 1
	game.select_controlled_camera()
	toast("COCKPIT VIEW" if view_mode == "cockpit" else "THIRD PERSON")


func click_lock() -> void:
	var under := {}
	if have_aim and cam != null:
		under = Core.pick(targets, cam.global_position, aim_point, float(L.value("aim", "pick_min_deg", 3.0)) * zoom_fov / float(L.value("aim", "zoom_fov_default", 58.0)), float(L.value("aim", "lock_range_m", 60000.0)))
	var before := locked_id
	locked_id = Core.next_lock(locked_id, under)
	if locked_id == "":
		locked_snapshot = {}
		if before != "":
			stats["unlocks"] = int(stats["unlocks"]) + 1
			toast("LOCK RELEASED")
		else:
			stats["empty_clicks"] = int(stats["empty_clicks"]) + 1
			toast("NO TARGET UNDER THE AIM POINT")
	else:
		locked_snapshot = under
		if before == "":
			stats["locks"] = int(stats["locks"]) + 1
			toast("LOCKED  " + String(under.get("name", locked_id)))
		else:
			stats["switches"] = int(stats["switches"]) + 1
			toast("LOCK SWITCHED  " + String(under.get("name", locked_id)))


func zoom_step(w: int) -> void:
	var lo := float(L.value("aim", "zoom_fov_min", 12.0))
	var hi := float(L.value("aim", "zoom_fov_default", 58.0))
	var step := float(L.value("aim", "zoom_step", 0.8))
	zoom_fov = clampf(zoom_fov * (step if w > 0 else 1.0 / step), lo, hi)
	stats["zoom_steps"] = int(stats["zoom_steps"]) + 1


func toast(text: String) -> void:
	if ui != null:
		ui.toast_text = text
		ui.toast_left = 1.6


func locked_target() -> Dictionary:
	for t in targets:
		if String(t["id"]) == locked_id:
			return t
	return locked_snapshot


# ---- the camera (called from camera_director.gd) ----------------------------------------------------------------------------------------------------

## A craft or the rover was taken: the angled third person is the default view; the cockpit view is applied by drive() each frame.
func on_select(d: Node3D, v: Node3D) -> void:
	_show_craft()
	if not L.flag("cockpit_cam_v58"):
		return
	if v.kind != "DROPSHIP" and v.kind != "ROVER":
		return
	if view_mode == "angled":
		d.orbit = deg_to_rad(float(L.value("aim", "angled_yaw_deg", 20.0)))
		d.pitch = -deg_to_rad(float(L.value("aim", "angled_pitch_deg", 12.0)))
		d.camera.fov = 75.0
		d.camera.near = 0.25
	else:
		_hide_craft(v)


## Returns true when the cockpit view has set the camera this frame (the director then skips its own chase code).
func drive(d: Node3D, _dt: float) -> bool:
	if not cockpit_active() or d.target == null:
		return false
	var v: Node3D = d.target
	if _hidden_craft != v:
		_hide_craft(v)
	var sample: Transform3D = d.follow_transform
	var off := _eye_offset(v)
	var basis: Basis
	if v.kind == "DROPSHIP" and v.plane_mode():
		basis = sample.basis.orthonormalized()
	elif v.kind == "DROPSHIP":
		basis = Basis.from_euler(Vector3(v.look_pitch * 0.75, v.look_yaw, 0.0))
	else:
		basis = Basis.from_euler(Vector3(clampf(d.pitch + deg_to_rad(float(L.value("aim", "angled_pitch_deg", 12.0))), -0.65, 0.3), sample.basis.get_euler().y + d.orbit, 0.0))
	var eye := sample.origin + sample.basis * off
	d.arm.spring_length = 0.0
	d.global_transform = Transform3D(basis, eye)
	d.camera.fov = float(L.value("aim", "cockpit_fov", 85.0))
	d.camera.near = 0.1
	return true


func _eye_offset(v: Node3D) -> Vector3:
	var table: Dictionary = L.value("aim", "cockpit_eye_offset", {})
	var key := String(v.actor_id) if "actor_id" in v else "rover"
	if v.kind == "ROVER":
		key = "rover"
	var arr = table.get(key, table.get("default", [0.0, 0.45, -0.4]))
	var seat_pos := Vector3.ZERO
	if v.get("seat_anchor") != null:
		seat_pos = (v.seat_anchor as Node3D).position
	var dy := 0.0
	if _e2_pit(v):   # TRB_E2_COCKPIT: +0.30 m over the default row; TRBEYE V68 (Claude1 8 Dec 11:01Z): +0.45 m = the approved camera point 6.35 m
		var F = load("res://fps/v66/ffx02/loader.gd")
		dy = float(F.value("e2_cockpit_eye_dy_trbeye", 0.45)) if F.flag("trbeye_v68") else float(F.value("e2_cockpit_eye_dy", 0.0))
	return seat_pos + Vector3(float(arr[0]), float(arr[1]) + dy, float(arr[2]))


## TRB_E2_COCKPIT: true for the Vulture while Trebuchet E2 is its model (ffx02_trebuchet_e2_v66) and values.e2_cockpit_drawn is on (default on).
func _e2_pit(v) -> bool:
	if v == null or String(v.get("actor_id")) != "vulture":
		return false
	var F = load("res://fps/v66/ffx02/loader.gd")
	return F.e2() and bool(F.value("e2_cockpit_drawn", true))


func _hide_craft(v: Node3D) -> void:
	_show_craft()
	if _e2_pit(v):   # TRB_E2_COCKPIT (Claude1 05:14Z): Trebuchet E2 has a real cockpit under its canopy; the craft stays drawn in the cockpit view
		return
	_hidden_craft = v
	_set_craft_meshes(v, false)


func _show_craft() -> void:
	if _hidden_craft != null and is_instance_valid(_hidden_craft):
		_set_craft_meshes(_hidden_craft, true)
	_hidden_craft = null


func _set_craft_meshes(v: Node, vis: bool) -> void:
	var m = v.get("model")
	if m is Node3D:
		(m as Node3D).visible = vis
	for c in v.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = vis


## What the cockpit instruments read (the layer draws it).
func cockpit_data() -> Dictionary:
	var v = game.possession.seat
	var cb := cam.global_basis if cam != null else Basis.IDENTITY
	var fwd := -cb.z
	var u := cb.inverse() * Vector3.UP
	var up2 := Vector2(u.x, -u.y)
	up2 = up2.normalized() if up2.length() > 0.001 else Vector2(0, -1)
	var d := {"pitch": asin(clampf(fwd.y, -1.0, 1.0)), "up2": up2, "fov": cam.fov if cam != null else 85.0, "heading": load("res://fps/v68/hdgfix/hdgfix.gd").heading_deg(fwd)}   # V68 HDGFIX (hdgfix_v68): clockwise like a compass and the tac map, 090 = east (+X); off = the V67 number
	d["speed"] = v.velocity.length() if "velocity" in v else v.linear_velocity.length() if "linear_velocity" in v else 0.0
	d["altitude"] = v.global_position.y
	d["throttle"] = float(v.throttle) if "throttle" in v and v.kind == "DROPSHIP" and v.plane_mode() else clampf(float(d["speed"]) / maxf(float(v.tuning.get("maximum", 100.0)), 1.0), 0.0, 1.0)
	d["title"] = String(v.display_name).replace(" / pilot", "").to_upper()
	d["state"] = String(v.flight_state).to_upper() if "flight_state" in v else ""
	if "boost_charge" in v and v.tuning.get("boostEnabled", false):
		d["boost"] = float(v.boost_charge)
		d["boosting"] = bool(v.boost_active)
	d["weapon"] = (String(gun.get("name", "")) + "   RANGE " + ("%.1f km" % (float(gun.get("range_m", 0.0)) / 1000.0))) if not gun.is_empty() else ""
	return d


# ---- per frame ---------------------------------------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if game == null or ui == null:
		return
	if ui.toast_left > 0.0:
		ui.toast_left = maxf(0.0, ui.toast_left - dt)
	var seat = game.possession.seat if game.possession != null else null
	if seat != _seat:
		_seat_changed(seat)
	cam = game.get_viewport().get_camera_3d()
	var k := kind()
	if k == "none" or game.paused:
		gun = {}
		leads = []
		have_aim = false
		_refresh_ui()
		return
	gun = _gun_for_seat()
	if k == "turret" and L.flag("seat_zoom_v58"):
		_apply_zoom()
	if gun.is_empty():
		leads = []
		have_aim = false
		_refresh_ui()
		return
	targets = collect_targets()
	_update_muzzle_and_aim()
	if locked_id != "":
		var found := false
		for t in targets:
			if String(t["id"]) == locked_id:
				locked_snapshot = t
				found = true
				break
		if not found:
			stats["lock_lost"] = int(stats["lock_lost"]) + 1
			locked_id = ""
			locked_snapshot = {}
			toast("LOCK LOST")
	leads = []
	if L.flag("leads_v58") and have_aim:
		var fwd := -muzzle.basis.z.normalized()
		var raw := Core.leads(targets, locked_id, muzzle.origin, fwd, {"range_m": gun["range_m"], "speed": gun["speed"], "cone_deg": float(L.value("aim", "lead_cone_deg", 30.0))}, int(L.value("aim", "lead_max", 3)))
		for r in raw:
			for t in targets:
				if String(t["id"]) == String(r["id"]):
					r["target_pos"] = t["pos"]
					break
			leads.append(r)
	_refresh_ui()


func _refresh_ui() -> void:
	ui.refresh(self)
	frame_ui.refresh(self)


func _seat_changed(seat) -> void:
	# a new seat starts clean: no lock carried across craft, the scope back at full field of view
	if _seat != null and is_instance_valid(_seat):
		_restore_turret_fov(_seat)
	_seat = seat
	locked_id = ""
	locked_snapshot = {}
	zoom_fov = float(L.value("aim", "zoom_fov_default", 58.0))
	if seat == null:
		_show_craft()


func _restore_turret_fov(seat: Object) -> void:
	if seat is StaticBody3D and game.combat != null and game.combat.links_ready and "slot" in seat:
		var c: Camera3D = game.combat.turrets[seat.slot].camera
		if c != null:
			c.fov = float(L.value("aim", "zoom_fov_default", 58.0))


func _apply_zoom() -> void:
	var seat = game.possession.seat
	if game.combat != null and game.combat.links_ready and "slot" in seat:
		game.combat.turrets[seat.slot].camera.fov = zoom_fov


func _gun_for_seat() -> Dictionary:
	var k := kind()
	var seat = game.possession.seat
	var id := seat_id()
	if k == "craft" and not (id in SabreM02.fighter_ids()):
		return {}
	if k == "turret" and not ("slot" in seat):
		return {}
	var table: Dictionary = L.value("aim", "guns", {})
	if not table.has(id):
		return {}
	var row: Dictionary = table[id]
	var mpu := m_per_u()
	var rng := float(row.get("range_m", 0.0))
	var w: Dictionary = (SimLoader.shots().get("weapons", {}) as Dictionary).get(String(row.get("weapon", "")), {})
	if w.has("range_u"):
		rng = float(w["range_u"]) * mpu
	return {"name": String(row.get("name", id)), "speed": load("res://wfx01/streak/j50_fx.gd").aim_speed(id, float(row.get("speed_mps", 1000.0))), "range_m": rng, "converge_m": float(row.get("converge_m", 0.0)), "weapon": String(row.get("weapon", ""))}


func m_per_u() -> float:
	var l3 = _l3()
	if l3 != null:
		return float(l3.m_per_u)
	return float(L.value("aim", "m_per_u", 0.65))


func _update_muzzle_and_aim() -> void:
	have_aim = false
	var seat = game.possession.seat
	var combat = game.combat
	if combat == null:
		return
	if kind() == "turret":
		if not combat.links_ready or not ("slot" in seat) or seat.slot >= combat.turrets.size():
			return
		muzzle = combat.turrets[seat.slot].muzzle.global_transform
	else:
		muzzle = combat.aircraft_muzzle(seat)
	var o := muzzle.origin
	var fwd := -muzzle.basis.z.normalized()
	var rng: float = gun["range_m"]
	var exclude: Array[RID] = []
	if kind() == "craft":
		exclude.append(seat.get_rid())
	var hit: Dictionary = combat.ray(o, o + fwd * rng, exclude)
	if not hit.is_empty():
		aim_point = hit.position
		aim_hit = true
	else:
		var conv: float = gun["converge_m"] if float(gun["converge_m"]) > 0.0 else minf(rng, 2500.0)
		aim_point = o + fwd * conv
		aim_hit = false
	have_aim = true


# ---- the targets -------------------------------------------------------------------------------------------------------------------------------------

## The 3D layer of the merged build (its hulls are the sim's ships), found once by climbing from this node's viewport; null in standalone R23.
func _l3() -> Object:
	if not _l3_searched:
		_l3_searched = true
		var n: Node = game.get_parent() if game != null else null
		while n != null:
			if "hulls" in n and "m_per_u" in n and "root3" in n:
				_l3_cache = n
				break
			n = n.get_parent()
	return _l3_cache


func collect_targets() -> Array:
	var out: Array = []
	for n in get_tree().get_nodes_in_group("aim_target_v58"):
		if n is Node3D and (n as Node3D).is_inside_tree():
			var vel := Vector3.ZERO
			if n.has_meta("aim_vel"):
				vel = n.get_meta("aim_vel")
			out.append({"id": String(n.get_meta("aim_id", n.name)), "name": String(n.get_meta("aim_name", n.name)), "pos": (n as Node3D).global_position, "vel": vel, "radius": float(n.get_meta("aim_radius", 20.0))})
	var l3 = _l3()
	if l3 != null:
		_collect_sim(l3, out)
	elif game.combat != null:
		_collect_capitals(out)
	return out


func _collect_sim(l3: Object, out: Array) -> void:
	var drop = l3.frame_ctl
	if drop == null or not ("spirit_uid" in drop) or l3.view == null or l3.view.sim == null:
		return
	var sim = l3.view.sim
	var spirit = drop._ship(sim, drop.spirit_uid)
	if spirit == null:
		return
	var mpu: float = l3.m_per_u
	for sh in sim.ships:
		if String(sh.faction) == String(spirit.faction) or not sh.is_active():
			continue
		var rec = l3.hulls.get(sh.uid)
		if rec == null:
			continue
		var node: Node3D = rec["node"]
		if not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var uid := int(sh.uid)
		if not _radius_cache.has(uid):
			var box: AABB = l3._aabb_of(node, Transform3D.IDENTITY)
			_radius_cache[uid] = clampf(box.size.length() * 0.5, 8.0, 400.0)
		var v2: Vector2 = sh.vel
		var vel: Vector3 = l3.root3.global_basis * Vector3(v2.x * mpu, 0.0, v2.y * mpu)
		out.append({"id": "u%d" % uid, "name": String(sh.stats.id).replace("_", " ").to_upper(), "pos": node.global_position, "vel": vel, "radius": _radius_cache[uid]})


func _collect_capitals(out: Array) -> void:
	var combat = game.combat
	if combat.capitals.is_empty():
		return
	var wanted: Array = []
	var seat = game.possession.seat
	if kind() == "turret":
		if combat.links_ready and "slot" in seat and seat.slot < combat.turrets.size():
			wanted = [String(combat.turrets[seat.slot].target)]
	elif seat_id() == "longsword":
		wanted = ["spirit", "car"]
	else:
		wanted = ["spirit"]
	for id in wanted:
		if not combat.capitals.has(id):
			continue
		var b: AABB = combat.capitals[id].bounds
		out.append({"id": "cap_" + String(id), "name": String(combat.capitals[id].name), "pos": b.get_center(), "vel": Vector3.ZERO, "radius": clampf(b.size.length() * 0.25, 20.0, 600.0)})
