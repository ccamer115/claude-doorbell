## V58 lane ARMS (S-2026-11-06-V58): the player's weapon systems on foot. Everything here is fiction (a video game).
## Grenades (frag with an arc, sticky plasma), Astra's reload timelines, weapons dropped by dead soldiers and taken with E, two guns in two slots, and the
## player's rifle swapped to Astra's assault rifle candidate (with the front clear of the aim point, R-P572-46). Astra candidates, not approved (R-P572-50).
## Switches in data/v58/arms.json (env REACH_<NAME>=off): grenades_v58, reloads_astra_v58, pickup_swap_v58, loadout_v58, player_ar_astra_v58 (seraph_pods_v58 is
## fps/v58/seraph_pods_v58.gd). All off = V57_2. Keys: docs/notes/v58/arms/KEYS.md. Views: the body (FPS) only (Rule 10).
## Built by fps/systems/demo.gd (one marked hunk); input arrives through the InputMap actions installed here (Rule 12): a node _input before demo's own.
extends Node

const V58 := preload("res://fps/v58/loader.gd")
const GunsV64A := preload("res://fps/v64/guns/loader.gd")   # V64 GUNS
const SimEyeV64P1 := preload("res://fps/v64/detfix/simeye.gd")   # V64 PREP1 (simeye_v64): the throw leaves the tick eye, as the rifle does
const PerfV61 := preload("res://fps/v61/perf/loader.gd")   # V61 PERF
var _screens_key_v61: Array = []   # V61 PERF (perf_v61): the weapon strip's last layout key
const Geom := preload("res://fps/v58/arms_geom.gd")
const Recovery := preload("res://fps/systems/recovery.gd")
const Audio := preload("res://fps/systems/audio.gd")
const VehDmgA := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG: a grenade hurts the land vehicles in its radius
const BounceV59 := preload("res://fps/v59/feela/bounce.gd")   # V59 FEELA BOUNCE (grenadebounce_v59)
const B8Rest := preload("res://fps/v58/b8rest_v58.gd")   # V58 ASTRA2: Astra's grenade blast and stuck glow (b8_grenade_v58)
const FpsFxV58 := preload("res://fps/v58/fpsfx_v58.gd")   # V58 ASTRAFPS: B8 muzzle / tracer / impact carriers
const AdsV58 := preload("res://fps/v58/ads_v58.gd")   # V58 ASTRAFPS: true aim down sight through the lens, the plasma pistol venting
const GunsFix := preload("res://fps/v58/fixguns_v58.gd")   # V58 FIXGUNS: frag_friction_v58
const HudTextV59 := preload("res://fps/v59/hudtext/loader.gd")   # V59 HUDTEXT (hudtext_v59): the pickup tags
const PlaceV59 := preload("res://fps/v59/hudtext/place.gd")      # V59 HUDTEXT
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const ScreensV59 := preload("res://fps/v59/screens/loader.gd")   # V59 SCREENS
const WfxVoices := preload("res://fps/v64/wfx/voices.gd")   # V64 WFX (sndtail_v64)
const WfxImpact := preload("res://fps/v64/wfx/impact3d.gd")   # V64 WFX (impact3d_v64)
static var strip_rect_v59 := Rect2()   ## V59 SCREENS: where the weapon strip's text is on the screen (the HUD plate keeps its prompt chip clear of it)
const KEYS := {"grenade": KEY_G, "grenade_type": KEY_T, "slot_1": KEY_1, "slot_2": KEY_2, "swap_weapon": KEY_X}
const MASK := 1 | 4 | 8 | 32

var game: Node
var rifle: Node3D
var timelines: Dictionary = {}
var slots: Array = [{}, {}]            ## each {id, ammo, reserve} or {} when empty
var held := 0
var swap_target := -1
var swap_swapped := false
var swap_pending := false
var swap_time := 0.4
var grenades: Dictionary = {}
var gsel := "frag"
var throw_left := 0.0
var throw_type := ""
var flying: Array = []                 ## grenades in the world
var booms: Array = []
var drops: Array = []
var seen_dead: Dictionary = {}
var hand: Node3D
var label: Label
var layer: CanvasLayer
var message := ""
var message_left := 0.0
var thrown := 0                        ## gauge counters
var blasts: Array = []
var picked := 0
var scenes: Dictionary = {}
var gun_ids_cache: Array = []
var lasthud := ""
var voices: Array = []
var voice_cursor := 0
var ads: Node = null                   # V58 ASTRAFPS: the ADS module (rifle.ads is the same node)


static func any_on() -> bool:
	for f in ["grenades_v58", "reloads_astra_v58", "pickup_swap_v58", "loadout_v58", "player_ar_astra_v58"]:
		if V58.flag(f):
			return true
	return false


static func install_actions() -> void:
	for action in KEYS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action)
		var phys := InputEventKey.new()
		phys.physical_keycode = KEYS[action]
		InputMap.action_add_event(action, phys)
		var logical := InputEventKey.new()
		logical.keycode = KEYS[action]
		InputMap.action_add_event(action, logical)


func reloads_on() -> bool:
	return V58.flag("reloads_astra_v58")


func gun_on() -> bool:
	return V58.flag("player_ar_astra_v58") and rifle != null and rifle.gun_mode


func setup(g: Node) -> void:
	game = g
	rifle = g.rifle
	name = "ArmsV58"
	add_to_group("arms_v58")
	install_actions()
	rifle.arms = self
	if AdsV58.on() or AdsV58.vent_on():   # V58 ASTRAFPS: built before the first gun is equipped
		ads = AdsV58.new()
		add_child(ads)
		ads.setup(game, rifle)
		rifle.ads = ads
	if FpsFxV58.on():   # V58 ASTRAFPS
		var fx := FpsFxV58.new()
		add_child(fx)
		fx.setup(game, rifle)
		rifle.fpsfx = fx
	swap_time = float(V58.value("arms", "swap_time_s", 0.4))
	var tf = FileAccess.open(String(V58.value("arms", "timelines", "")), FileAccess.READ)
	if tf != null:
		var d = JSON.parse_string(tf.get_as_text())
		if d is Dictionary:
			timelines = d
	var sg = V58.value("arms", "start_grenades", {"frag": 2, "plasma": 2})
	grenades = {"frag": int(sg.get("frag", 2)), "plasma": int(sg.get("plasma", 2))}
	if V58.flag("player_ar_astra_v58"):
		var start = V58.value("arms", "start_loadout", ["assault_rifle", "sidearm"])
		var weapons: Dictionary = V58.value("arms", "weapons", {})
		for i in range(2):
			if V58.flag("loadout_v58") or i == 0:
				if i < (start as Array).size() and weapons.has(start[i]):
					slots[i] = {"id": String(start[i]), "ammo": int(weapons[start[i]]["mag"]), "reserve": int(weapons[start[i]]["reserve"])}
		held = 0
		_equip_held()
	_build_hud()
	for i in range(6):
		if DisplayServer.get_name() != "headless":
			var v := AudioStreamPlayer3D.new()
			v.bus = "Effects"
			v.unit_size = 10
			v.max_distance = 160
			add_child(v)
			voices.append(v)
	if V58.flag("pickup_swap_v58") and gun_on():
		_place_rack.call_deferred()


func _build_hud() -> void:
	layer = CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	label = Label.new()
	label.anchor_left = 1.0
	label.anchor_right = 1.0
	label.anchor_top = 1.0
	label.anchor_bottom = 1.0
	label.offset_left = -520
	label.offset_right = -18
	label.offset_top = -150
	label.offset_bottom = -92
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color("dfe8e6"))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(label)


func spec_of(id: String) -> Dictionary:
	var weapons: Dictionary = V58.value("arms", "weapons", {})
	return (weapons.get(id, {}) as Dictionary).duplicate()


func _scene(path: String) -> PackedScene:
	if not scenes.has(path):
		scenes[path] = load(path)
	return scenes[path]


func _equip_held() -> void:
	var s: Dictionary = slots[held]
	if s.is_empty():
		return
	var spec := spec_of(String(s["id"]))
	var tl: String = String(spec.get("timeline", ""))
	var keys: Array = []
	if tl != "" and timelines.has(tl):
		keys = (timelines[tl]["keys"] as Array)
		spec["controller"] = String(timelines[tl]["controller"])
	if GunsV64A.on() and not keys.is_empty():   # V64 GUNS: the final gun carries its own reload animation; the old timeline only sets how long the reload takes
		spec["reload_s"] = float(keys[keys.size()-1]["t_s"])
		keys = []
		spec["controller"] = ""
	var glb_path: String = AdsV58.glb_path(String(s["id"]), String(spec["glb"]))   # V58 ASTRAFPS: Astra's aim variant (SightEye, a lens on the scoped guns)
	if String(s["id"]) == "plasma_pistol" and AdsV58.vent_on() and AdsV58.vent_scene_path() != "":
		keys = []       # V58 ASTRAFPS: the reload is plasma venting only, no part of the gun moves (Costa, 7 Nov)
		spec["controller"] = ""
	rifle.equip_v58(String(s["id"]), spec, keys, _scene(glb_path))
	rifle.ammo = int(s["ammo"])
	rifle.reserve = int(s["reserve"])


func reset_loadout() -> void:
	if not gun_on():
		rifle.ammo = 30
		rifle.reserve = 180
		return
	var start = V58.value("arms", "start_loadout", ["assault_rifle", "sidearm"])
	var weapons: Dictionary = V58.value("arms", "weapons", {})
	for i in range(2):
		slots[i] = {}
		if (V58.flag("loadout_v58") or i == 0) and i < (start as Array).size():
			slots[i] = {"id": String(start[i]), "ammo": int(weapons[start[i]]["mag"]), "reserve": int(weapons[start[i]]["reserve"])}
	held = 0
	_equip_held()
	var sg = V58.value("arms", "start_grenades", {"frag": 2, "plasma": 2})
	grenades = {"frag": int(sg.get("frag", 2)), "plasma": int(sg.get("plasma", 2))}


## ---- input (the bound actions; Rule 12) -------------------------------------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if load("res://fps/v66/desert/tacmap.gd").is_open():
		return   # DESERTMAP (desdraw_v66): the open desert map takes the keys (demo.gd apply_input); nothing else acts on them
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if game == null or game.paused or game.possession.mode != "ON_FOOT":
		return
	if event.is_action_pressed("grenade") and V58.flag("grenades_v58"):
		throw_start()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("grenade_type") and V58.flag("grenades_v58"):
		gsel = "plasma" if gsel == "frag" else "frag"
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("slot_1") and V58.flag("loadout_v58") and gun_on():
		select(0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("slot_2") and V58.flag("loadout_v58") and gun_on():
		select(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("swap_weapon") and V58.flag("loadout_v58") and gun_on():
		select(1 - held)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use") and V58.flag("pickup_swap_v58") and gun_on():
		if try_pickup():
			get_viewport().set_input_as_handled()


## ---- slots ---------------------------------------------------------------------------------------------------------------------------------------------------------

func store_current() -> void:
	if not slots[held].is_empty():
		slots[held]["ammo"] = rifle.ammo
		slots[held]["reserve"] = rifle.reserve


func select(i: int) -> bool:
	if i == held or slots[i].is_empty() or rifle.swap_left > 0.0:
		return false
	store_current()
	rifle.reload_left = 0.0
	rifle.reload_committed = false
	if rifle.controller != null:
		rifle.controller.position = rifle.controller_rest
	held = i
	_begin_swap()
	return true


func _begin_swap() -> void:
	swap_pending = true
	swap_swapped = false
	rifle.begin_swap(swap_time)   # V58 SMP2: the rifle's weapon machine moves to `swapping` and owns swap_left (a swap cancels a reload)
	rifle.set_aiming(false)   # V58 SMP2: aiming has one writer


## Called by the rifle each tick while it swaps: dip the viewmodel, change the gun at the bottom of the dip.
func swap_step(left: float) -> void:
	var u := 1.0 - left / maxf(swap_time, 0.01)
	rifle.set_swap_dip(sin(u * PI) * 0.28)   # V58 SMP2: swap_dip has one writer
	if not swap_swapped and u >= 0.5:
		swap_swapped = true
		_equip_held()
	if left <= 0.0:
		rifle.set_swap_dip(0.0)   # V58 SMP2
		swap_pending = false
		if not swap_swapped:
			swap_swapped = true
			_equip_held()


func loadout() -> Dictionary:
	store_current()
	return {"held": held, "slots": slots.duplicate(true), "grenades": grenades.duplicate()}


## For lane POINTS and the shop: put a gun in the hands. Fills an empty slot, else replaces the held gun (which is dropped at the feet).
func give_weapon(id: String, ammo := -1, reserve := -1) -> bool:
	var spec := spec_of(id)
	if spec.is_empty() or not gun_on():
		return false
	var a: int = int(spec["mag"]) if ammo < 0 else ammo
	var r: int = int(spec["reserve"]) if reserve < 0 else reserve
	store_current()
	for i in range(2):
		if not slots[i].is_empty() and slots[i]["id"] == id:
			slots[i]["reserve"] = int(slots[i]["reserve"]) + a + r
			if i == held:
				rifle.reserve = int(slots[i]["reserve"])
			return true
	var into := -1
	for i in range(2):
		if slots[i].is_empty():
			into = i
			break
	if into < 0:
		into = held
		var old: Dictionary = slots[held]
		make_drop(String(old["id"]), _feet() + _flat_forward() * 0.9, int(old["ammo"]), int(old["reserve"]))
	slots[into] = {"id": id, "ammo": a, "reserve": r}
	held = into
	_begin_swap()
	return true


func _feet() -> Vector3:
	return game.player.global_position


func _flat_forward() -> Vector3:
	var f: Vector3 = -game.player.global_basis.z
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


## ---- drops ---------------------------------------------------------------------------------------------------------------------------------------------------------

func make_drop(id: String, pos: Vector3, ammo: int, reserve: int) -> Node3D:
	var spec := spec_of(id)
	if spec.is_empty():
		return null
	var max_drops: int = int(V58.value("arms", "drop_max", 14))
	while drops.size() >= max_drops:
		var old: Dictionary = drops.pop_front()
		if is_instance_valid(old["node"]):
			(old["node"] as Node).queue_free()
	var root := Node3D.new()
	root.name = "DropV58_" + id
	game.add_child(root)
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var down := Recovery.ray(space, pos + Vector3.UP * 1.0, pos + Vector3.DOWN * 3.0, 1 | 4 | 8, [])
	var ground: Vector3 = down.get("position", pos)
	root.global_position = ground
	var gun: Node3D = _scene(GunsV64A.glb_path(id) if GunsV64A.on() else String(spec["glb"])).instantiate()   # V64 GUNS
	gun.rotation.z = PI * 0.5            # lies on its side
	gun.position.y = 0.09
	root.add_child(gun)
	var tag := Label3D.new()
	tag.text = String(spec["name"])
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.0035
	tag.font_size = 48
	tag.outline_size = 10
	tag.position.y = 0.55
	tag.modulate = Color("dfe8e6")
	if HudTextV59.flag("hudtext_v59"):   # V59 HUDTEXT (H5-5): a tag that keeps one screen size (_v59_tags sets its pixel size each frame); hidden until placed
		tag.font_size = 32
		tag.outline_size = 6
		tag.name = "TagV59"
		tag.visible = false
	root.add_child(tag)
	drops.append({"node": root, "id": id, "ammo": ammo, "reserve": reserve, "age": 0.0})
	return root


func nearest_drop() -> int:
	var reach: float = float(V58.value("arms", "pickup_reach_m", 2.2))
	var fast66: bool = load("res://fps/v66/desert/demo_desert.gd").active   # ARMSFAST (C++ lane, 28 Nov; desert only): the E list is built only when a drop is in reach (it was built every tick: 20 % of the 190-soldier tick); same answer
	if not fast66 and game.interaction_prompt() != "":
		reach = minf(reach, 1.2)      # a seat, door or lift is in reach too: the gun wins only when it lies right at the feet
	var best := -1
	var best_d := reach
	var p: Vector3 = _feet()
	for i in range(drops.size()):
		var n: Node3D = drops[i]["node"]
		if not is_instance_valid(n):
			continue
		var d: float = Vector2(n.global_position.x - p.x, n.global_position.z - p.z).length()
		if d <= best_d and absf(n.global_position.y - p.y) < 2.2:
			best_d = d
			best = i
	if fast66 and best >= 0 and best_d > 1.2 and game.interaction_prompt() != "":
		return -1   # ARMSFAST: a seat, door or lift is in reach too: only a gun right at the feet wins (the same answer as shrinking the reach first)
	return best


func try_pickup() -> bool:
	var i := nearest_drop()
	if i < 0:
		return false
	var d: Dictionary = drops[i]
	drops.remove_at(i)
	if is_instance_valid(d["node"]):
		(d["node"] as Node).queue_free()
	picked += 1
	return give_weapon(String(d["id"]), int(d["ammo"]), int(d["reserve"]))


func _place_rack() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var base: Vector3 = _feet()
	var basis: Basis = game.player.global_basis
	for r in V58.value("arms", "rack", []):
		var o: Array = r["offset"]
		var spec := spec_of(String(r["gun"]))
		if spec.is_empty():
			continue
		make_drop(String(r["gun"]), base + basis * Vector3(float(o[0]), float(o[1]), float(o[2])), int(spec["mag"]), int(spec["reserve"]))


func _poll_dead() -> void:
	if game.soldiers == null:
		return
	var frac: float = float(V58.value("arms", "drop_ammo_frac", 0.6))
	for s in game.soldiers.soldiers:
		if not is_instance_valid(s) or s.alive or seen_dead.has(s.get_instance_id()):   # keyed by instance: director.reset() reuses the ids
			continue
		seen_dead[s.get_instance_id()] = true
		if s.weapon == null:
			continue
		if load("res://fps/v66/desert/desfar.gd").drop_skipped(game, s):   # DESERTMAP (desfar_v66): on the desert a soldier who falls far from the player leaves no weapon on the ground (each drop loads a gun model); false otherwise
			continue
		var gid: String = String(s.weapon.id)
		var wid := _weapon_for_gun(gid)
		var spec := spec_of(wid)
		if spec.is_empty():
			continue
		make_drop(wid, s.global_position, maxi(1, int(round(float(spec["mag"]) * frac))), int(spec["mag"]))


## The soldiers' gun ids (data/merge02/soldiers.json) are the weapon ids here, except the rifles.
func _weapon_for_gun(gid: String) -> String:
	return gid


## ---- grenades ------------------------------------------------------------------------------------------------------------------------------------------------------

func gdef(t: String) -> Dictionary:
	return (V58.value("arms", "grenades", {}) as Dictionary).get(t, {})


func throw_start() -> bool:
	if throw_left > 0.0 or rifle.swap_left > 0.0 or int(grenades.get(gsel, 0)) <= 0:
		if int(grenades.get(gsel, 0)) <= 0:
			_say("No %s grenades" % String(gdef(gsel).get("name", gsel)).to_lower())
		return false
	var release_s: float = float(V58.value("arms", "throw", {}).get("release_s", 0.25))   # V58 SMP2: read once, handed to the weapon machine too
	if not rifle.begin_throw(release_s):   # V58 SMP2 (throw_gate_v58): the weapon machine takes the throw (it cancels a reload and blocks the shot); false = refused
		return false
	throw_type = gsel
	throw_left = release_s
	rifle.set_aiming(false)   # V58 SMP2
	if hand == null:
		hand = Node3D.new()
		game.player.eye.add_child(hand)
	for c in hand.get_children():
		c.queue_free()
	hand.add_child(_scene(String(gdef(throw_type)["glb"])).instantiate())
	hand.visible = true
	return true


func _throw_release() -> void:
	var th: Dictionary = V58.value("arms", "throw", {})
	var cam: Camera3D = game.player.eye
	var fwd: Vector3 = -cam.global_basis.z
	var right: Vector3 = cam.global_basis.x
	var dir: Vector3 = fwd.rotated(right, deg_to_rad(float(th.get("up_deg", 8.0)))).normalized()
	var origin: Vector3 = SimEyeV64P1.eye(game.player) + fwd * 0.45 + right * 0.12 - cam.global_basis.y * 0.08
	var vel: Vector3 = dir * float(th.get("speed_mps", 15.0)) + game.player.velocity * 0.5
	var d: Dictionary = gdef(throw_type)
	var node: Node3D = _scene(String(d["glb"])).instantiate()
	game.add_child(node)
	node.global_position = origin
	grenades[throw_type] = int(grenades[throw_type]) - 1
	thrown += 1
	flying.append({"type": throw_type, "node": node, "pos": origin, "vel": vel, "fuse": float(d["fuse_s"]) if not bool(d["sticky"]) else float(th.get("max_flight_s", 4.0)),
		"stuck": false, "stuck_to": null, "local": Vector3.ZERO, "rest": false, "release_pos": origin, "release_vel": vel, "first_hit": null, "age": 0.0, "bounces": 0})
	if hand != null:
		hand.visible = false
	rifle.set_swap_dip(0.0)   # V58 SMP2: the one-token change in the release (swap_dip has one writer); the grenade itself is untouched


func _step_grenades(dt: float) -> void:
	var th: Dictionary = V58.value("arms", "throw", {})
	var g_acc := Vector3(0.0, -float(th.get("gravity", 9.8)), 0.0)
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var excl: Array[RID] = [game.player.get_rid()]
	for i in range(flying.size() - 1, -1, -1):
		var g: Dictionary = flying[i]
		var d: Dictionary = gdef(String(g["type"]))
		g["age"] = float(g["age"]) + dt
		g["fuse"] = float(g["fuse"]) - dt
		if bool(g["stuck"]):
			var to_node = g["stuck_to"]
			if to_node != null and is_instance_valid(to_node) and (to_node as Node3D).is_inside_tree():
				g["pos"] = (to_node as Node3D).to_global(g["local"])
		elif bool(g.get("slide", false)) and not bool(g["rest"]):
			_slide_step(g, dt, space, excl)   # V58 FIXGUNS (frag_friction_v58, C2-05)
		elif not bool(g["rest"]):
			var pos: Vector3 = g["pos"]
			var vel: Vector3 = g["vel"]
			var to: Vector3 = pos + vel * dt + g_acc * (0.5 * dt * dt)
			var hit := Recovery.ray(space, pos, to, MASK | VehFix.shot_mask(), excl)
			if hit.is_empty():
				g["pos"] = to
				g["vel"] = vel + g_acc * dt
			else:
				if g["first_hit"] == null:
					g["first_hit"] = hit["position"]
				var n: Vector3 = hit["normal"]
				if bool(d["sticky"]):
					g["stuck"] = true
					g["fuse"] = float(d["fuse_s"])
					g["pos"] = hit["position"] + n * 0.04
					g["vel"] = Vector3.ZERO
					var col = hit["collider"]
					if col is Object and (col as Object).has_meta("m02_soldier"):
						g["stuck_to"] = (col as Object).get_meta("m02_soldier")
						g["local"] = (g["stuck_to"] as Node3D).to_local(hit["position"])
					elif col is Node3D:
						g["stuck_to"] = col
						g["local"] = (col as Node3D).to_local(g["pos"])
				else:
					var vend: Vector3 = vel + g_acc * dt
					var vn: float = vend.dot(n)
					if vn < 0.0:
						vend -= n * vn * (1.0 + BounceV59.restitution(float(d["bounce"]), n))   # V59 FEELA BOUNCE (grenadebounce_v59)
					var fs: Dictionary = V58.value("arms", "frag_slide", {})
					var gf: bool = GunsFix.friction_on() and not fs.is_empty() and n.y > 0.5
					vend = vend - (vend - n * vend.dot(n)) * (BounceV59.grip(float(fs.get("bounce_grip", 0.15))) if gf else 0.15)   # V59 FEELA BOUNCE (the friction path only: the wave-14 path stays as it was)   # V58 FIXGUNS: the contact grip is data when the friction is on (0.15 is the wave-14 number)
					g["pos"] = hit["position"] + n * 0.04
					g["vel"] = vend
					g["bounces"] = int(g["bounces"]) + 1
					if gf and (vend.dot(n) < float(fs.get("settle_vn_mps", 1.5)) or BounceV59.over_limit(int(g["bounces"]))):   # V59 FEELA BOUNCE: the cap   # V58 FIXGUNS: too little bounce left to hop: it slides on the surface and friction takes the speed
						g["slide"] = true
						g["slide_n"] = n
						g["vel"] = vend - n * vend.dot(n)
					elif vend.length() < 1.2 and n.y > 0.5:
						g["rest"] = true
						g["vel"] = Vector3.ZERO
		var node: Node3D = g["node"]
		if is_instance_valid(node):
			node.global_position = g["pos"]
			if bool(g["stuck"]) and String(g["type"]) == "plasma":      # V58 ASTRA2 (b8_grenade_v58): the stuck glow, read from the real stuck state and fuse
				var b8s = B8Rest.get_for(game)
				if b8s != null:
					b8s.stuck_glow(g, node, float(d["fuse_s"]))
			if not bool(g["stuck"]) and not bool(g["rest"]):
				node.rotate_x(dt * 9.0)
				node.rotate_z(dt * 5.0)
		if float(g["fuse"]) <= 0.0:
			_explode(g)
			flying.remove_at(i)


## V58 FIXGUNS (frag_friction_v58, C2-05): the frag in sliding contact. Sliding friction takes `friction_mu` x gravity off its speed along the surface every second (data/v58/arms.json
## frag_slide); it follows the floor with a short ray down; a wall in the way, or the floor falling away, ends the slide (the normal flight and bounce take over); under `rest_mps` it rests.
func _slide_step(g: Dictionary, dt: float, space: PhysicsDirectSpaceState3D, excl: Array[RID]) -> void:
	var fs: Dictionary = V58.value("arms", "frag_slide", {})
	var th: Dictionary = V58.value("arms", "throw", {})
	var n: Vector3 = g["slide_n"]
	var v: Vector3 = g["vel"]
	v -= n * v.dot(n)
	var mu: float = float(fs.get("friction_mu", 1.2)) if GunsFix.control_mu < 0.0 else GunsFix.control_mu
	var sp: float = maxf(0.0, v.length() - mu * float(th.get("gravity", 9.8)) * dt)
	v = v.normalized() * sp if v.length() > 0.0001 else Vector3.ZERO
	g["vel"] = v
	if sp < float(fs.get("rest_mps", 1.2)):
		g["rest"] = true
		g["slide"] = false
		g["vel"] = Vector3.ZERO
		return
	var pos: Vector3 = g["pos"]
	var to: Vector3 = pos + v * dt
	var wall := Recovery.ray(space, pos, to + v.normalized() * 0.1, MASK | VehFix.shot_mask(), excl)
	if not wall.is_empty():
		g["slide"] = false   # a wall: the ordinary bounce answers next step
		return
	var down := Recovery.ray(space, to + n * 0.3, to - n * 0.3, MASK | VehFix.shot_mask(), excl)
	if down.is_empty():
		g["slide"] = false   # the floor ends: it falls
		return
	var nn: Vector3 = down["normal"]
	if nn.y < 0.5:
		g["slide"] = false
		return
	g["pos"] = down["position"] + nn * 0.04
	g["slide_n"] = nn


func _explode(g: Dictionary) -> void:
	var d: Dictionary = gdef(String(g["type"]))
	var pos: Vector3 = g["pos"]
	var radius: float = float(d["radius_m"])
	var base: float = float(d["damage"])
	var edge: float = float(d["edge_frac"])
	var hits: Array = []
	if game.soldiers != null:
		for s in game.soldiers.soldiers:
			if not is_instance_valid(s) or not s.alive or s.team == "unsc":
				continue
			var chest: Vector3 = s.chest_pos()
			var dist: float = chest.distance_to(pos)
			if dist > radius:
				continue
			var amount: float = base * lerpf(1.0, edge, dist / radius)
			if not game.soldiers.los(pos + Vector3.UP * 0.3, chest, []):
				amount *= 0.25
			if g["stuck_to"] == s:
				amount += float(d.get("stuck_bonus", 0.0))
			var before: float = s.hp
			s.take_damage(amount, "torso", pos, -1000, "grenade_" + String(g["type"]))
			hits.append({"id": s.id, "amount": amount, "hp_before": before})
	VehDmgA.splash(game, pos, radius, base, "blast", {"team": "unsc", "id": -1000, "label": String(d["name"])}, null, edge)   # V58 VEHDMG: a grenade hurts the land vehicles in its radius
	var pd: float = _feet().distance_to(pos)
	var self_hit := 0.0
	if pd <= radius:
		self_hit = base * lerpf(1.0, edge, pd / radius) * float(V58.value("arms", "throw", {}).get("self_damage_frac", 0.35))
		if game.vitals != null:
			game.vitals.damage(self_hit, "Own " + String(d["name"]).to_lower() + " grenade")
	blasts.append({"type": g["type"], "pos": pos, "hits": hits, "self": self_hit, "stuck_to": g["stuck_to"] != null, "first_hit": g["first_hit"], "release_pos": g["release_pos"], "release_vel": g["release_vel"], "age": g["age"]})
	_boom(pos, Color(String(d["colour"])), radius, String(g["type"]))
	_boom_sound(String(d["sound"]), pos)
	if game.fx != null:
		game.fx.impact(pos, Vector3.UP, String(g["type"]) == "plasma", true)
	if is_instance_valid(g["node"]):
		(g["node"] as Node).queue_free()


func _boom(pos: Vector3, colour: Color, radius: float, gtype: String = "") -> void:
	var root := Node3D.new()
	game.add_child(root)
	root.global_position = pos
	var b8 = B8Rest.get_for(game)      # V58 ASTRA2 (b8_grenade_v58): Astra's blast carrier in place of the sphere; the omni light and the 0.45 s law stay
	var carrier: Node3D = b8.blast(gtype) if (b8 != null and gtype != "") else null
	if carrier != null:
		root.add_child(carrier)
		var lt := OmniLight3D.new()
		lt.light_color = colour
		lt.omni_range = radius * 2.0
		lt.light_energy = 6.0
		root.add_child(lt)
		booms.append({"node": root, "mat": null, "light": lt, "age": 0.0, "radius": radius, "b8": carrier, "b8_node": b8})
		return
	var m := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
	sph.radial_segments = 24
	sph.rings = 12
	m.mesh = sph
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = colour
	WfxImpact.soften(mat, radius)   # V64 WFX (impact3d_v64): the grenade ball is soft where it meets the floor or a wall
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(m)
	var light := OmniLight3D.new()
	light.light_color = colour
	light.omni_range = radius * 2.0
	light.light_energy = 6.0
	root.add_child(light)
	booms.append({"node": root, "mat": mat, "light": light, "age": 0.0, "radius": radius})


func _boom_sound(path: String, pos: Vector3) -> void:
	if game.audio != null:
		game.audio.record("grenade:" + path.get_file(), pos, true)
	if voices.is_empty():
		return
	var v: AudioStreamPlayer3D = WfxVoices.pick(voices, voice_cursor, WfxVoices.make.bind(self, true, 10.0, 160.0))   # V64 WFX (sndtail_v64; off = the ring)
	voice_cursor += 1
	v.global_position = pos
	v.stream = load(path)
	v.volume_db = -3.0
	v.play()
	WfxVoices.started(v, v.stream, path)   # V64 WFX


func play_shot(id: String, pos: Vector3) -> void:
	if game.audio != null:
		game.audio.play_gun(id, pos, -6.0)


func _say(t: String) -> void:
	message = t
	message_left = 1.6


## ---- the tick ------------------------------------------------------------------------------------------------------------------------------------------------------

## V59 HUDTEXT BEGIN (hudtext_v59; H5-5): the pickup tags. V58_1's tags were world-sized (48 px at 0.0035 m: 0.17 m a letter, wider than the 0.9 m between two rack guns up close, 3 to 4 times
## the HUD's type, running into each other and off the screen's edge). Now each tag is drawn at tag_px screen pixels whatever its distance, the nearest first; a tag that would
## touch another, the weapon line or the map, or leave the screen, steps up a line (twice), else is hidden until it can be read. Tags farther than tag_max_m are hidden.
## tag_log = what was drawn this frame ([{"tag", "rect"}], in this viewport's pixels), the gauge's read (gauge arm RACK; it measures the nodes itself too).
var tag_log: Array = []
var _v59_run: Dictionary = {}   ## tag instance id -> consecutive frames it could be placed (a tag shows only after tag_show_frames in a row: no one-frame flicker at an edge)
var tags_hidden := 0     ## gauge counter: tags not drawn, last frame
var tag_why: Dictionary = {}   ## gauge read: tag text -> why it was hidden ("edge": the first spot is not wholly inside the screen margin; "overlap": it meets another tag or the HUD)


func _process(_dt: float) -> void:
	if drops.is_empty() or not HudTextV59.flag("hudtext_v59"):
		tag_log = []
		return
	_v59_tags()


func _v59_obstacles() -> Array:
	var out: Array = []
	if label != null and is_instance_valid(label) and label.is_visible_in_tree() and label.text != "":
		out.append(label.get_global_rect())
	var ui = game.get("ui") if game != null else null
	if ui != null and ui.get("minimap") != null and is_instance_valid(ui.minimap) and ui.minimap.visible:
		out.append((ui.minimap as Control).get_global_rect())
	if ui != null and ui.get("plate") != null and is_instance_valid(ui.plate) and (ui.plate as Control).visible:   # the themed HUD's boxes (the ON FOOT panel, the ammo chip, the clock, the prompt, the toast)
		for k in ["identity", "clock", "toast", "panel", "help", "ammo", "prompt", "compass"]:
			var pr = ui.plate.rects.get(k, Rect2())
			if pr is Rect2 and (pr as Rect2).size.x > 0.0:
				out.append(pr)
	return out


func _v59_tags() -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_3d()
	tag_log = []
	tags_hidden = 0
	if cam == null:
		return
	var vsize := vp.get_visible_rect().size
	var tan_half := tan(deg_to_rad(cam.fov) * 0.5)
	var focal: float = (vsize.y if cam.keep_aspect == Camera3D.KEEP_HEIGHT else vsize.x) * 0.5 / maxf(tan_half, 0.001)
	var px: float = HudTextV59.value("tag_px", 14.0)
	var margin: float = HudTextV59.value("tag_edge_margin_px", 8.0)
	var gap: float = HudTextV59.value("tag_gap_px", 4.0)
	var max_m: float = HudTextV59.value("tag_max_m", 9.0)
	var bounds := Rect2(Vector2(margin, margin), vsize - Vector2(margin, margin) * 2.0)
	var fixed: Array = _v59_obstacles()
	var items: Array = []
	var tags: Array = []
	for d in drops:
		var n: Node3D = d["node"]
		if not is_instance_valid(n):
			continue
		var tag := n.get_node_or_null("TagV59") as Label3D
		if tag == null:
			continue
		var depth: float = -(cam.global_transform.affine_inverse() * tag.global_position).z
		if depth <= 0.1 or depth > max_m:
			tag.visible = false
			tags_hidden += 1
			_v59_run[tag.get_instance_id()] = 0
			continue
		tag.pixel_size = px * depth / (focal * float(tag.font_size))
		var f: Font = tag.font if tag.font != null else ThemeDB.fallback_font
		var wpx: float = f.get_string_size(tag.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tag.font_size).x * px / float(tag.font_size)
		var hpx: float = px * 1.25
		var c: Vector2 = cam.unproject_position(tag.global_position)
		var base := Rect2(c - Vector2(wpx, hpx) * 0.5, Vector2(wpx, hpx))
		var cands: Array = [base]
		for k in range(1, 1 + int(HudTextV59.value("tag_steps", 2.0))):   # the spots a line up (twice)
			cands.append(Rect2(base.position + Vector2(0.0, -float(k) * (hpx + gap)), base.size))
		items.append({"id": tags.size(), "prio": depth, "cands": cands})
		tags.append(tag)
	var res: Array = PlaceV59.place(items, bounds, gap, fixed)
	tag_why = {}
	for i in range(res.size()):
		var tag: Label3D = tags[i]
		if not bool(res[i]["shown"]):
			tag.visible = false
			tags_hidden += 1
			tag_why[tag.text] = "edge" if not PlaceV59.fits(res[i]["rect"], bounds) else "overlap"
			_v59_run[tag.get_instance_id()] = 0
			continue
		_v59_run[tag.get_instance_id()] = int(_v59_run.get(tag.get_instance_id(), 0)) + 1
		if int(_v59_run[tag.get_instance_id()]) < int(HudTextV59.value("tag_show_frames", 3.0)):   # placeable, but not yet for long enough
			tag.visible = false
			tags_hidden += 1
			tag_why[tag.text] = "settling"
			continue
		tag.visible = true
		tag.offset = Vector2(0.0, float(res[i]["ci"]) * (px * 1.25 + gap) * float(tag.font_size) / px)   # up, in the tag's own font pixels
		tag_log.append({"tag": tag.text, "rect": res[i]["rect"]})
## V59 HUDTEXT END


# V59 SCREENS BEGIN: the weapon strip hides while the requisition menu (U) is open (it was drawn over the menu's CLOSE button)
var _menu_v59: Node = null


var _menu_look_v66 := 0   ## DESERTMAP: ticks until the next menu search on the desert
func _menu_open_v59() -> bool:
	if not ScreensV59.on():
		return false
	if _menu_v59 == null or not is_instance_valid(_menu_v59):
		if load("res://fps/v66/desert/demo_desert.gd").active:   # DESERTMAP (desertgame_v66): no menu on the desert = a whole-tree search every tick (7 ms a tick with 96 soldiers); ARMSFAST 28 Nov: never searched: the tree tells us when a ReqMenu is added (the once-a-second search cost 6.8 ms at 190 soldiers, C++ lane)
			if _menu_look_v66 == 0 and is_inside_tree():
				_menu_look_v66 = 1
				get_tree().node_added.connect(func(n: Node) -> void:
					if String(n.name) == "ReqMenu":
						set("_menu_v59", n))
			return false
		_menu_v59 = get_tree().root.find_child("ReqMenu", true, false) if is_inside_tree() else null
	return _menu_v59 != null and (_menu_v59 as CanvasItem).is_visible_in_tree()
# V59 SCREENS END


func _physics_process(dt: float) -> void:
	# V59 SCREENS BEGIN (screens_v59): the weapon strip sits above the ammo chip at every HUD scale (it straddled the chip's border at 3440x1440, HUD scale 1.6)
	var screens_key_v61: Array = [label.get_viewport_rect().size, label.text, label.visible] if (label != null and (PerfV61.on() or load("res://fps/v66/desert/demo_desert.gd").active)) else []   # V61 PERF (perf_v61); DESERTMAP 28 Nov: on the desert too (perf_v61 is off in its rows; this block re-measured the font every tick: 13 % of the 190-soldier tick, 15 ms spikes, C++ lane profile)
	if label != null and ScreensV59.on() and (screens_key_v61.is_empty() or screens_key_v61 != _screens_key_v61):   # V61 PERF: the strip's place is worked out again only when the window, the text or its showing changed (V60: every physics tick, a font measure per line and six layout writes)
		_screens_key_v61 = screens_key_v61
		var vh: float = label.get_viewport_rect().size.y
		var hs: float = clampf(vh / 900.0, 1.0, 2.0)   # the plate's own scale (hud_theme_v58.gd s_of)
		var hm: float = 16.0 * hs
		var vw: float = label.get_viewport_rect().size.x
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # wrapped in a column that leaves the prompt chip and the status panel clear
		label.offset_right = -hm
		label.offset_left = -hm - clampf(vw * 0.34, 260.0, 520.0)
		label.offset_bottom = -(hm + 62.0 * hs + 8.0 * hs)
		if load("res://fps/v66/seatprompt/seatprompt.gd").on() and load("res://fps/v64/feel/art_fmx01.gd").on():   # V66 HUDFIX: the FMX-01 ammo panel is taller than the V58 chip: the weapon strip sits above it (Costa's laptop playtest 27 Nov: "blocked by the weapon and ammo panel")
			label.offset_bottom = -(hm + 112.0 * hs)
		label.offset_top = label.offset_bottom - 140.0
		var fnt: Font = label.get_theme_font("font")
		var colw: float = clampf(vw * 0.34, 260.0, 520.0)
		var widest := 0.0
		var nlines := 0
		for ln in label.text.split("\n"):
			if String(ln) == "":
				continue
			var lw: float = fnt.get_string_size(String(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			widest = maxf(widest, minf(lw, colw))
			nlines += int(ceilf(lw / colw))
		var sh: float = float(nlines) * label.get_line_height()
		strip_rect_v59 = Rect2(Vector2(vw - hm - widest, vh + label.offset_bottom - sh), Vector2(widest, sh)) if (label.visible and nlines > 0) else Rect2()
	# V59 SCREENS END
	if game == null or game.paused:
		return
	if throw_left > 0.0:
		if game.possession.mode != "ON_FOOT":
			throw_left = 0.0
			if hand != null:
				hand.visible = false
			rifle.set_swap_dip(0.0)   # V58 SMP2
			rifle.end_throw()   # V58 SMP2: the weapon machine leaves `throwing`
		else:
			var total: float = float(V58.value("arms", "throw", {}).get("release_s", 0.25))
			throw_left = maxf(0.0, throw_left - dt)
			var u: float = 1.0 - throw_left / maxf(total, 0.01)
			if hand != null:
				hand.position = Vector3(0.22, -0.30, -0.40).lerp(Vector3(0.10, -0.06, -0.62), u)
				hand.rotation = Vector3(-u * 0.9, 0.0, 0.0)
			rifle.set_swap_dip(sin(u * PI) * 0.12)   # V58 SMP2
			if throw_left <= 0.0:
				_throw_release()
				rifle.end_throw()   # V58 SMP2: the weapon machine leaves `throwing`
	if swap_pending and rifle.swap_left <= 0.0:   # a swap cut short (cancel_inputs): finish it
		swap_pending = false
		if not swap_swapped:
			swap_swapped = true
			_equip_held()
		rifle.set_swap_dip(0.0)   # V58 SMP2
	_step_grenades(dt)
	for i in range(booms.size() - 1, -1, -1):
		var b: Dictionary = booms[i]
		b["age"] = float(b["age"]) + dt
		var u2: float = float(b["age"]) / 0.45
		if u2 >= 1.0:
			(b["node"] as Node).queue_free()
			booms.remove_at(i)
			continue
		if b.has("b8"):      # V58 ASTRA2: sampled by Astra's own function; the light follows the same law
			(b["b8_node"]).sample_blast(b["b8"], float(b["age"]), float(b["radius"]))
			(b["light"] as OmniLight3D).light_energy = 6.0 * (1.0 - u2)
			continue
		var s: float = float(b["radius"]) * 0.6 * (1.0 - pow(1.0 - u2, 3.0))
		(b["node"] as Node3D).get_child(0).scale = Vector3.ONE * maxf(s, 0.05)
		var c: Color = (b["mat"] as StandardMaterial3D).albedo_color
		c.a = 0.55 * (1.0 - u2)
		(b["mat"] as StandardMaterial3D).albedo_color = c
		(b["light"] as OmniLight3D).light_energy = 6.0 * (1.0 - u2)
	if V58.flag("pickup_swap_v58"):
		_poll_dead()
		var life: float = float(V58.value("arms", "drop_life_s", 90))
		for i in range(drops.size() - 1, -1, -1):
			var dr: Dictionary = drops[i]
			dr["age"] = float(dr["age"]) + dt
			if float(dr["age"]) > life or not is_instance_valid(dr["node"]):
				if is_instance_valid(dr["node"]):
					(dr["node"] as Node).queue_free()
				drops.remove_at(i)
	if message_left > 0.0:
		message_left = maxf(0.0, message_left - dt)
	_update_hud()


func _update_hud() -> void:
	if label == null:
		return
	var foot: bool = game.possession.mode == "ON_FOOT"
	label.visible = foot and not _menu_open_v59()   # V59 SCREENS: not over the requisition menu's CLOSE button
	if not foot:
		return
	var lines: PackedStringArray = []
	if gun_on():
		var parts: PackedStringArray = []
		for i in range(2):
			if slots[i].is_empty():
				continue
			var nm: String = String(spec_of(String(slots[i]["id"])).get("name", slots[i]["id"]))
			parts.append(("[%d] %s" % [i + 1, nm]) if i == held else ("%d %s" % [i + 1, nm]))
		lines.append("   ".join(parts) + "   X swap")
	if V58.flag("grenades_v58"):
		lines.append("G throw %s x%d     T %s x%d" % [String(gdef(gsel).get("name", gsel)), int(grenades[gsel]), String(gdef("plasma" if gsel == "frag" else "frag").get("name", "")), int(grenades["plasma" if gsel == "frag" else "frag"])])
	if V58.flag("pickup_swap_v58") and gun_on():
		var i := nearest_drop()
		if i >= 0:
			lines.append("E take " + String(spec_of(String(drops[i]["id"])).get("name", drops[i]["id"])))
	if message_left > 0.0:
		lines.append(message)
	var txt := "\n".join(lines)
	if txt != lasthud:
		lasthud = txt
		label.text = txt
