## COCKPITAIM diagnosis probe (Costa 15 Dec 02:06Z: "in the drawbridge or the trebuchet ... in cockpit view, I can't aim the reticle to shoot").
## Boots the desert like tests/v70offrows/ri_hoveraxes.gd, seats the craft (--craft=pelican|vulture), climbs into hover, then per view
## (third person / cockpit) and per input (rest, W 1 s, mouse Y) prints: camera pitch, nose pitch, reticle screen spot, the guns' aim point
## (its distance and what the ray hit), and after a burst of fire the angle between the round's line and the reticle's ray. Test code only.
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const HUD := preload("res://fps/v67/hudimp/hudimp.gd")
var game: Node
var craft: Node3D
var id := "pelican"
var flight := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--craft="):
			id = String(a).substr(8)
		if String(a) == "--flight":
			flight = true
	for k in ["REACH_DESERTGAME_V66", "REACH_AIRDMG_V66", "REACH_ENGINEDMG_V66", "REACH_FLIGHTDMG_V67", "REACH_CRAFTW1_ROSTER_V66", "REACH_CRAFTW1_V66", "REACH_CRAFTW1_ZONES_V66", "REACH_CRAFTW1_WALK_V66"]:
		OS.set_environment(k, "on")
	OS.set_environment("REACH_DESERT_SOLDIERS", "4")
	for k in ["REACH_SURVIVAL_V67", "REACH_SURVCLEAR_V67", "REACH_DROPIN_V67", "REACH_BASEDROP_V67", "REACH_FLYIN_V69", "REACH_S4GSTART_V67"]:
		OS.set_environment(k, "off")
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(500.0).timeout.connect(func(): print("CPAIM watchdog"); quit(2))
	_run.call_deferred()


func _guns():
	return load("res://fps/v66/vulghost/vulguns.gd") if id == "vulture" else load("res://fps/v66/l2feel/craftguns.gd")


func _aim() -> Vector3:
	var G = _guns()
	return G._aim(craft, game.combat) if id == "vulture" else G._aim(game.combat, craft)


func _ret() -> Vector2:
	var rp: Array = HUD.stats.get("reticle_pos", [])
	return rp[0] if not rp.is_empty() else Vector2(-1, -1)


func _snap(tag: String) -> void:
	var cam := root.get_viewport().get_camera_3d()
	var fw := -cam.global_basis.z
	var nose := -craft.global_basis.z
	var a := _aim()
	var ex: Array[RID] = [craft.get_rid()]
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + fw * 1500.0, 1 | 4, ex)
	var hit: Dictionary = craft.get_world_3d().direct_space_state.intersect_ray(q)
	var hn := "-"
	if not hit.is_empty():
		var col = hit.collider
		hn = "%s (%s) %.1f m, own %s" % [String((col as Node).name), (col as Node).get_class(), cam.global_position.distance_to(hit.position), str(craft.is_ancestor_of(col))]
	var rp := _ret()
	var ap := cam.unproject_position(a) if not cam.is_position_behind(a) else Vector2(-9999, -9999)
	var vp := root.get_viewport().get_visible_rect().size
	print("CPAIM %s %-14s view %s  cam pitch %+6.1f  nose pitch %+6.1f  reticle %s (centre %s)  aim %.0f m at screen %s (off %.0f px)  centre ray hits %s" % [id, tag, String(game.aim_v58.view_mode),
		rad_to_deg(asin(clampf(fw.y, -1, 1))), rad_to_deg(asin(clampf(nose.y, -1, 1))), str(rp.round()), str((vp * 0.5).round()), cam.global_position.distance_to(a), str(ap.round()), ap.distance_to(rp), hn])


func _fire(tag: String) -> void:
	var meta := "vulguns_v66" if id == "vulture" else "craftguns_v66"
	var n0 := 0
	if craft.has_meta(meta):
		n0 = int((craft.get_meta(meta) as Dictionary).get("rounds", 0))
	var cam := root.get_viewport().get_camera_3d()
	RI.button(MOUSE_BUTTON_LEFT, true)
	await RI.frames(self, 2)
	var rp := _ret()
	var ray_o := cam.project_ray_origin(rp)
	var ray_d := cam.project_ray_normal(rp)
	var a := _aim()
	var live: Array = (craft.get_meta(meta) as Dictionary).get("live", []) if craft.has_meta(meta) else []
	RI.button(MOUSE_BUTTON_LEFT, false)
	if live.is_empty():
		print("CPAIM %s %-14s FIRE no live round" % [id, tag])
		return
	var r: Dictionary = live[live.size() - 1]
	var fr: Vector3 = r.from
	var to: Vector3 = r.to
	var sd := (to - fr).normalized()
	var rng := ray_o.distance_to(a)
	var on_ret := ray_o + ray_d * rng
	var p := fr + sd * fr.distance_to(on_ret)
	print("CPAIM %s %-14s FIRE round dir vs reticle ray %.1f deg; at the aim range (%.0f m) the round passes %.1f m from the reticle point" % [id, tag, rad_to_deg(sd.angle_to(ray_d)), rng, p.distance_to(on_ret)])
	await RI.frames(self, 20)


func _phase(tag: String) -> void:
	await RI.frames(self, 30)
	_snap(tag + " rest")
	await _fire(tag + " rest")
	RI.key(KEY_W, true)
	await RI.frames(self, 50)
	RI.key(KEY_W, false)
	_snap(tag + " W")
	await _fire(tag + " W")
	for i in 40:
		RI.look(Vector2(0, 6))
		await RI.frames(self, 1)
	_snap(tag + " mouseY")
	RI.key(KEY_S, true)
	await RI.frames(self, 50)
	RI.key(KEY_S, false)
	await RI.frames(self, 60)


func _run() -> void:
	await RI.frames(self, 60)
	await RI.tap(self, KEY_ESCAPE, 4)
	await RI.frames(self, 120)
	craft = null
	for c in game.aircraft:
		if is_instance_valid(c) and String(c.get("actor_id")) == id:
			craft = c
			break
	if craft == null:
		print("CPAIM FAIL no %s" % id)
		quit(1)
		return
	if not bool(game.possession.enter(craft, false)):
		print("CPAIM FAIL not seated")
		quit(1)
		return
	await RI.frames(self, 20)
	RI.key(KEY_SPACE, true)
	await RI.frames(self, 200)
	RI.key(KEY_SPACE, false)
	await RI.frames(self, 90)
	print("CPAIM %s airborne y %.1f state %s plane %s hud reticles %s" % [id, craft.global_position.y, str(craft.get("flight_state")), str(craft.plane_mode()), str(HUD.stats.get("reticles"))])
	if String(game.aim_v58.view_mode) != "angled":
		game.aim_v58.toggle_view()
	await _phase("third")
	game.aim_v58.toggle_view()
	await _phase("cockpit")
	quit(0)
