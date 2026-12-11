## J-20261128-97 #19 "All vehicle guns work (UNSC craft, Seraph, Vulture)". Fiction: a video game.
## Measured from the master (29 Nov, snapshot J-97): combat.gd tick() routes the left mouse button only for a TURRET seat, the ids in sabre_m02.gun_ids()
## (Seraph, Sabre, the Banshees), the Longsword's nuke (space only: nuclear_launch_safe needs exterior.is_space) and the Vulture (vulguns_v66). The Falcon,
## the Hawk and the Pelican have no branch at all (active_owner() is null for them), so their trigger did nothing; the Longsword had nothing in the desert.
## And combat.impact() hurts only craft (airdmg) and capital ships: a Seraph or Banshee bolt that met a soldier or a vehicle did nothing (its shot_fired sim
## shot reaches the Spirit's world only, through client/merge02/fps_door_m02.gd).
##   craftguns_v66   the Falcon, Hawk, Pelican (and the Longsword out of space) fire a nose gun on LMB: 3D tracers (the Vulture's lit capsule and tapered
##                   sleeve, never a flat card) from the model's MUZZLE nodes, aimed at the cross inside cone_deg of the nose, landing like the Vulture's rounds.
##   craftground_v66 a craft bolt (combat.gd projectile, owner "car") landing on a soldier, a vehicle or a target hurts it (ground()).
## The look of these rounds is borrowed from VULGHOST (the Vulture's approved gun); a craft-by-craft look is a Fable step (gap row G-J97-CRAFTGUN-LOOK).
extends RefCounted

const L := preload("res://fps/v66/l2feel/loader.gd")
const FCTL := preload("res://fps/v67/flightctl/flightctl.gd")   # V67 FLIGHTCTL (cached: no load() per tick)
const VG := preload("res://fps/v66/vulghost/vulguns.gd")
const IDS := ["falcon", "hawk", "pelican", "longsword"]

static var stats := {"rounds": 0, "landed": 0, "soldier_hits": 0, "vehicle_hits": 0, "target_hits": 0, "ground_bolts": 0}
static var control_nofire := false   ## gauge control only: the branch is taken but no round leaves (CRAFTGUN red control)
static var control_narrow := false   ## gauge control only: the old 1|4 shot mask (CRAFTGROUND red control: soldiers are never met)


static func on() -> bool:
	return L.flag("craftguns_v66")


static func ground_on() -> bool:
	return L.flag("craftground_v66")


## combat.gd tick(): this seat's LMB is ours.
static func handles(craft) -> bool:
	if not on() or craft == null or not is_instance_valid(craft):
		return false
	var id := String(craft.get("actor_id"))
	if not IDS.has(id):
		return false
	if id == "longsword":
		return not bool(craft.get("in_space"))   # in space the Longsword keeps its nuke (combat.gd's own branch)
	return true


static func _st(craft) -> Dictionary:
	if not craft.has_meta("craftguns_v66"):
		var mz: Array = []
		var m: Node3D = craft.get("model")
		if m != null:
			var stack: Array = [m]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				if n is Node3D and String(n.name).to_upper().begins_with("MUZZLE"):
					mz.append(n)
				for ch in n.get_children():
					stack.append(ch)
		craft.set_meta("craftguns_v66", {"cd": 0.0, "side": 0, "muzzles": mz, "flashes": [], "live": []})
	return craft.get_meta("craftguns_v66")


## The nose point when the package names no muzzle: the craft's -Z end, a third of its height up (craft metres from its tuning row).
static func _nose_point(craft) -> Vector3:
	var t: Dictionary = craft.get("tuning") if craft.get("tuning") is Dictionary else {}
	return (craft as Node3D).to_global(Vector3(0.0, float(t.get("height", 4.0)) * 0.35, -float(t.get("length", 12.0)) * 0.5 - 0.6))


static func _aim(combat, craft) -> Vector3:
	var cam: Camera3D = (craft as Node3D).get_viewport().get_camera_3d()
	var nose := -(craft as Node3D).global_basis.z
	if cam == null:
		return (craft as Node3D).global_position + nose * 800.0
	var from := cam.global_position
	var far := from - cam.global_basis.z * 1500.0
	var ex: Array[RID] = FCTL.aim_ex(craft)   # V67 FLIGHTCTL: with the camera behind the nose its ray crosses the craft's own bodies (off: the craft alone)
	var hit: Dictionary = combat.ray(from, far, ex)
	return hit.get("position", far)


static func tick(combat, craft, dt: float, cmd: Dictionary) -> void:
	VG.make_assets()
	var s := _st(craft)
	s.cd = maxf(0.0, float(s.cd) - dt)
	_runner(craft)
	if FCTL.db_tick(combat, craft, s, dt, cmd):   # V67 FLIGHTCTL (flightctl_v67): Drawbridge X swaps chin gun / roof missiles; missile mode fires here
		return
	if not bool(cmd.get("fire", false)) or float(s.cd) > 0.0:
		return
	var r := L.row("craftguns", String(craft.actor_id))
	s.cd = 1.0 / maxf(0.5, float(r.get("rate", 6.0)))
	if control_nofire:
		return
	var at: Vector3
	var mzs: Array = FCTL.db_muzzles(craft, s, s.muzzles)   # V67 FLIGHTCTL: the Drawbridge's gun is its chin gun only (off: every MUZZLE*)
	if not mzs.is_empty() and is_instance_valid(mzs[int(s.side) % mzs.size()]):
		at = (mzs[int(s.side) % mzs.size()] as Node3D).global_position
	else:
		at = _nose_point(craft)
	s.side = int(s.side) + 1
	var nose := -(craft as Node3D).global_basis.z.normalized()
	var dir: Vector3 = (_aim(combat, craft) - at).normalized()
	var cone := deg_to_rad(FCTL.cone_deg(craft, float(r.get("cone_deg", 20.0))))   # V67S4b FLIGHT: the hover gun gimballed to the camera (flightctl_v67)
	var off := nose.angle_to(dir)
	if off > cone and off > 0.0001:
		dir = nose.slerp(dir, cone / off).normalized()   # the round leaves at the edge of the gun's arc nearest the cross
	FCTL.note_shot(craft, at, dir)
	_round(combat, craft, s, at, dir, r)


static func _round(combat, craft, s: Dictionary, at: Vector3, dir: Vector3, r: Dictionary) -> void:
	var speed := float(r.get("speed", 600.0))
	var rng := speed * float(r.get("life", 2.5))
	var ex: Array[RID] = [craft.get_rid()]
	var hit: Dictionary = ray(combat, at, at + dir * rng, ex, true)
	var end: Vector3 = hit.get("position", at + dir * rng)
	var node: Node3D = null
	var gunlook_j97: bool = load("res://fps/v66/gunlook/gunlook.gd").craft_round(craft, at, dir, at.distance_to(end), speed)   # J-97 FX (tracers_v66): the round and its flash from the shared 3D renderer (no node per round); false = the borrowed tracer as before
	if not gunlook_j97:
		node = Node3D.new()
		node.top_level = true
		_runner(craft).add_child(node)
		node.global_transform = VG._pose(at, dir)
		VG._tracer_model(node)
	(s.live as Array).append({"node": node, "from": at, "to": end, "t": 0.0, "T": maxf(at.distance_to(end) / speed, 0.02), "hit": hit, "row": r})
	if not gunlook_j97:   # J-97 FX
		VG._flash(craft, s, at, dir, 0.9)
	combat.play_sound("shot")
	stats.rounds = int(stats.rounds) + 1


static func _runner(craft) -> Node:
	var rn: Node = craft.get_node_or_null("CraftGunsRunnerJ97")
	if rn == null:
		rn = Runner.new()
		rn.name = "CraftGunsRunnerJ97"
		rn.craft = craft
		craft.add_child(rn)
	return rn


class Runner extends Node:
	var craft
	func _process(dt: float) -> void:
		if craft == null or not craft.has_meta("craftguns_v66"):
			return
		var s: Dictionary = craft.get_meta("craftguns_v66")
		var G = load("res://fps/v66/l2feel/craftguns.gd")
		G.VG._fade_flashes(s, dt)
		var live: Array = s.live
		for i in range(live.size() - 1, -1, -1):
			var r: Dictionary = live[i]
			r.t = float(r.t) + dt
			var k := clampf(float(r.t) / float(r.T), 0.0, 1.0)
			if is_instance_valid(r.node):
				(r.node as Node3D).global_position = (r.from as Vector3).lerp(r.to, k)
			if k >= 1.0:
				live.remove_at(i)
				if is_instance_valid(r.node):
					(r.node as Node).queue_free()
				G._land(craft.get_parent(), r.hit, r.to, float(r.row.get("soldier_damage", 30.0)), float(r.row.get("vehicle_damage", 20.0)), String(craft.actor_id))


## One round arrives (the Vulture's landing rule, with this gun's damage): a target counts a hit, a soldier takes soldier_dmg, a vehicle or craft vehicle_dmg.
static func _land(game, hit: Dictionary, at: Vector3, soldier_dmg: float, vehicle_dmg: float, label: String) -> void:
	if hit.is_empty():
		return
	stats.landed = int(stats.landed) + 1
	var col = hit.get("collider")
	if col != null and not is_instance_valid(col):
		return
	var normal: Vector3 = hit.get("normal", Vector3.UP)
	if col != null and col.has_method("hit"):
		col.hit()
		stats.target_hits = int(stats.target_hits) + 1
	elif col != null and col.has_meta("m02_soldier"):
		if L.hurt_soldier(game, col, at, soldier_dmg, "craft_" + label):
			stats.soldier_hits = int(stats.soldier_hits) + 1
	elif load("res://fps/v58/vehdmg_v58.gd").player_round(game, col, vehicle_dmg, label.capitalize(), int(hit.get("shape", -1))):
		stats.vehicle_hits = int(stats.vehicle_hits) + 1
	var fb = game.rifle.feedback if game != null and game.get("rifle") != null and game.rifle.get("feedback") != null else null
	if fb != null:
		fb.impact(at, normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "sand")


## The shot ray. combat.ray() looks at layers 1|4 only, and the soldiers' hit boxes are layer 32 (fps/merge02/soldier.gd LAYER_HIT), the vehicles 8: a craft
## round could never meet a soldier (measured in the code: this is also why the Vulture's chin cannon, which uses combat.ray, never hurt infantry).
## wide = always the full mask (this lane's own rounds); else the full mask only while craftground_v66 is on (the Vulture's cannon, the craft bolts).
static func ray(combat, a: Vector3, b: Vector3, ex: Array[RID], wide := false) -> Dictionary:
	var mask := (1 | 4 | 8 | 32) if (wide or ground_on()) else (1 | 4)
	if control_narrow:
		mask = 1 | 4
	return (combat as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, mask, ex))


## combat.gd impact(): a craft bolt (owner "car": the Seraph, Sabre and Banshee guns) met something that is not a craft. The craft case stays airdmg's.
static func ground(combat, projectile: Dictionary, hit: Dictionary) -> void:
	if not ground_on() or projectile.get("nuclear", false) or String(projectile.get("owner", "")) != "car" or hit.is_empty():
		return
	var col = hit.get("collider")
	if col == null or not is_instance_valid(col):
		return
	var A = load("res://fps/v66/crash/airdmg.gd")
	if A.on() and A.is_craft(col):
		return
	var game = combat.game
	var dmg := float(projectile.get("damage", 0.0))
	var at: Vector3 = hit.get("position", Vector3.ZERO)
	stats.ground_bolts = int(stats.ground_bolts) + 1
	if col.has_method("hit"):
		col.hit()
		stats.target_hits = int(stats.target_hits) + 1
	elif col.has_meta("m02_soldier"):
		if L.hurt_soldier(game, col, at, dmg * float(L.value("craftground", "soldier_x", 1.0)), "craft_bolt"):
			stats.soldier_hits = int(stats.soldier_hits) + 1
	elif load("res://fps/v58/vehdmg_v58.gd").player_round(game, col, dmg * float(L.value("craftground", "vehicle_x", 0.5)), "Craft gun", int(hit.get("shape", -1))):
		stats.vehicle_hits = int(stats.vehicle_hits) + 1
