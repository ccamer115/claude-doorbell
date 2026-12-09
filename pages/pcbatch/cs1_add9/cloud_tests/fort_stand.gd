extends SceneTree
## V68 FORTTURRET cloud gate (CTR01-FORT, Claude2 8 Dec 2026). A STAND-IN world: flat ground at grade, the Anvil layout's own collision (every art box of
## every wall-kit piece and building, data/v66/desert/anvil_collision_art.json, one shape per box as J-34R's ring bodies), stand-in survival/game nodes.
## The code under test is the REAL fps/v68/fortturret/*.gd and the REAL fps/v67/survival/baseguns.gd (rounds, flak, splash, tracers); the VEHDMG stand-in
## carries the three hook lines copied from the patched vehdmg_v58.gd (FT-HOOKS checks they match byte for byte).
##   godot --headless --path . --script res://tests/v68/fortturret/fort_stand.gd -- --gate=off|place|fire|damage|los|walk|hooks [--patched=<path>]
## Reds (each must FAIL): off with REACH_FORTTURRET_V68=on; place with REACH_FORTTURRET_CONTROL=count3 / shift / center; fire with ...=nofire;
##   damage with ...=nodamage; fire with REACH_BASEGUN_CONTROL=nodamage (the base guns' damage path is the one used); walk with --red=blade.
## Fiction: a video game.

const FTL := preload("res://fps/v68/fortturret/loader.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

var gate := "place"
var red := ""
var patched := ""
var game: Node3D
var surv: Node
var ft: Node = null
var world_bodies := 0
var world_shapes := 0


class FxStub extends Node:
	var muzzles := 0
	var impacts := 0
	var at: Array = []
	func muzzle(_xf, _k) -> void: muzzles += 1
	func impact(a, _b = null, _c = null, _d = null, _e = null) -> void:
		impacts += 1
		if at.size() < 400: at.append(a)
	func recoil_turret(_n) -> void: pass


class SoldierDir extends RefCounted:
	var soldiers: Array = []


class Soldier extends Node3D:
	var alive := true
	var team := "cov"
	var hp := 100.0
	var id := 77
	var taken := 0.0
	var last_sid := 0
	var last_gun := ""
	func eye_pos() -> Vector3: return global_position + Vector3(0, 1.6, 0)   # CS1 ADD7b: soldier.gd's eye / chest / facing (the stub brain's cone needs them)
	func chest_pos() -> Vector3: return global_position + Vector3(0, 1.2, 0)
	func forward() -> Vector3: return -global_transform.basis.z
	func take_damage(amount: float, _part: String, _at: Vector3, _sid: int, _gun: String = "") -> float:
		if not alive: return 0.0
		last_sid = _sid
		last_gun = _gun
		taken += amount
		hp -= amount
		if hp <= 0.0: alive = false
		return amount


class Ship extends RefCounted:
	var c: Node3D
	var vel := Vector3.ZERO
	func busy() -> bool: return true


class SurvStub extends Node:
	var game: Node = null
	var ships: Array = []
	var bombers: Array = []
	var beetles: Array = []
	var clock := 0.0
	var lines: Array = []
	var _doc: Dictionary = {}
	func sec(k: String, _d = null):
		if _doc.is_empty():
			_doc = JSON.parse_string(FileAccess.open("res://data/v67/survival_waves.json", FileAccess.READ).get_as_text())
		var v = (_doc.get("values", {}) as Dictionary).get(k, {})
		return v if v is Dictionary else {}
	func paused() -> bool: return false
	func say(l: String) -> void:
		lines.append(l)
		print(l)
	static func mmss(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]
	func _physics_process(dt: float) -> void: clock += dt


class GameStub extends Node3D:
	var fx: Node = null
	var soldiers = null
	var veh58: Array = []
	var player = null
	var combat = null
	var possession = null
	var paused := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--gate="): gate = s.substr(7)
		elif s.begins_with("--red="): red = s.substr(6)
		elif s.begins_with("--patched="): patched = s.substr(10)
	_run.call_deferred()


func _world() -> void:
	var lay: Dictionary = load("res://sim/v66/desert/loader.gd").json("anvil_layout.json")
	var coll: Dictionary = load("res://sim/v66/desert/loader.gd").json("anvil_collision_art.json")
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var gs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(1200, 2, 1200)
	gs.shape = gb
	gs.position = Vector3(0, -1, 0)
	ground.add_child(gs)
	game.add_child(ground)
	var rings := {}
	for w in lay["walls"]:
		var r := String(w["ring"])
		if not rings.has(r):
			var b := StaticBody3D.new()
			b.name = "AnvilRing_" + r
			game.add_child(b)
			rings[r] = b
			world_bodies += 1
		var p: Dictionary = w["pos"]
		var bas := Basis(Vector3.UP, deg_to_rad(float(w["godot_rotation_y_deg"])))
		var hs := float(w.get("height_scale", 1.0))
		if hs != 1.0:
			bas = bas * Basis.from_scale(Vector3(1, hs, 1))
		_shapes(rings[r], coll, String(w["glb"]).get_file(), Transform3D(bas, Vector3(float(p["x"]), 0, float(p["z"]))))
	for bd in lay["buildings"]:
		var b := StaticBody3D.new()
		b.name = "AnvilBody_" + String(bd["id"])
		game.add_child(b)
		world_bodies += 1
		var p: Dictionary = bd["pos"]
		_shapes(b, coll, String(bd["source_glb"]).get_file(), Transform3D(Basis(Vector3.UP, deg_to_rad(float(bd["godot_rotation_y_deg"]))), Vector3(float(p["x"]), 0, float(p["z"]))))


func _shapes(body: StaticBody3D, coll: Dictionary, glb: String, xf: Transform3D) -> void:
	for r in coll.get("pieces", {}).get(glb, []):
		var sh: Shape3D
		var local := Transform3D.IDENTITY
		if r.has("p"):
			var pts := PackedVector3Array()
			var p: Array = r["p"]
			for k in range(0, p.size(), 3):
				pts.append(Vector3(float(p[k]), float(p[k + 1]), float(p[k + 2])))
			var cv := ConvexPolygonShape3D.new()
			cv.points = pts
			sh = cv
		else:
			var x: Array = r["x"]
			var c: Array = r["c"]
			local = Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))), Vector3(float(c[0]), float(c[1]), float(c[2])))
			var bx := BoxShape3D.new()
			bx.size = Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2]))
			sh = bx
		var ow := body.create_shape_owner(body)
		body.shape_owner_add_shape(ow, sh)
		body.shape_owner_set_transform(ow, xf * local)
		world_shapes += 1


func _setup(build_world := true) -> void:
	game = GameStub.new()
	game.name = "Game"
	root.add_child(game)
	var fx := FxStub.new()
	fx.name = "Fx"
	game.add_child(fx)
	game.fx = fx
	game.soldiers = SoldierDir.new()
	if build_world:
		_world()
	surv = SurvStub.new()
	surv.name = "SurvivalV67"
	surv.game = game
	game.add_child(surv)
	ft = load("res://fps/v68/fortturret/fortturret.gd").attach_ft(surv)
	for i in 3:
		await physics_frame


func _run() -> void:
	match gate:
		"off": await _gate_off()
		"place": await _gate_place()
		"fire": await _gate_fire()
		"damage": await _gate_damage()
		"los": await _gate_los()
		"walk": await _gate_walk()
		"hooks": _gate_hooks()
		"ai": await _gate_ai()
		"aicrowd": await _gate_aicrowd()
		"credit": await _gate_credit()
		"underfire": await _gate_underfire()
		_: print("FT-STAND: unknown gate " + gate)
	quit(0)


## the expected spots, computed here from the layout on its own (not through the code under test)
func _expect() -> Dictionary:
	var lay: Dictionary = load("res://sim/v66/desert/loader.gd").json("anvil_layout.json")
	var out := {}
	for v in lay["vertices"]:
		if String(v["ring"]) == "firebase_command" and String(v["id"]) in ["v0", "v16"]:
			var s := Vector2.ZERO
			for b in (v["incident"] as Dictionary).keys():
				s += Vector2(cos(deg_to_rad(float(b))), sin(deg_to_rad(float(b))))
			var o := (-s).normalized()
			out[String(v["id"])] = Vector3(float(v["x"]) + o.x * 2.75, 0.0, float(v["z"]) + o.y * 2.75)
	return out


func _gate_off() -> void:
	await _setup(false)
	var n := game.find_children("CTR01_*", "", true, false).size()
	var ok := ft == null and surv.get_node_or_null("FortTurretsV68") == null and n == 0 and not game.has_meta("fortturret_v68_node")
	print("FT-OFF: %s (switch %s: node %s, CTR-01 models %d, game meta %s; want none = today's run: the base-gun chairs only)" % ["PASS" if ok else "FAIL", str(FTL.flag()), str(ft != null), n, str(game.has_meta("fortturret_v68_node"))])


func _gate_place() -> void:
	await _setup()
	if ft == null:
		print("FT-PLACE: FAIL (no turret node: switch %s)" % str(FTL.flag()))
		return
	var exp := _expect()
	var rows: Array = []
	var pos_ok := true
	var ids: Array = []
	for t in ft.turrets:
		var p: Vector3 = (t.root as Node3D).global_position
		var want: Vector3 = exp.get(String(t.vid), Vector3.INF)
		var dev := p.distance_to(want) if want != Vector3.INF else INF
		var yaw := rad_to_deg((t.root as Node3D).global_rotation.y)
		ids.append(String(t.vid))
		if dev > 0.02 or absf(yaw - 90.0) > 0.5:
			pos_ok = false
		rows.append("%s at (%.3f, %.3f, %.3f) off by %.3f m, yaw %.2f" % [String(t.vid), p.x, p.y, p.z, dev, yaw])
	ids.sort()
	var count_ok: bool = ft.turrets.size() == 2 and ids == ["v0", "v16"] and game.find_children("CTR01_*", "", true, false).size() == 2
	# crewless: no seat, chair, boarding point, camera or E entry anywhere under the turrets
	var crew := 0
	for n in ft.find_children("*", "", true, false):
		if n is Camera3D or n.get("board_anchor") != null or String(n.name).to_lower().contains("seat") or String(n.name).to_lower().contains("chair"):
			crew += 1
	# clipping: every turret hull against the world (kit + buildings + ground excluded: the pedestal stands on the ground)
	var space := game.get_world_3d().direct_space_state
	var hits := 0
	var what: Array = []
	for t in ft.turrets:
		var body: StaticBody3D = t.body
		for ow in body.get_shape_owners():
			for si in body.shape_owner_get_shape_count(ow):
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = body.shape_owner_get_shape(ow, si)
				q.transform = body.global_transform * body.shape_owner_get_transform(ow)
				q.margin = 0.0
				q.exclude = [body.get_rid(), (t.head_body as StaticBody3D).get_rid(), (game.get_node("Ground") as StaticBody3D).get_rid()]
				for h in space.intersect_shape(q, 64):
					hits += 1
					what.append("%s<-%s" % [String(t.vid), String((h.collider as Node).name)])
	var ok := count_ok and pos_ok and crew == 0 and hits == 0
	print("FT-PLACE: %s (count %d %s -> %s; spots %s -> %s; crew nodes %d; hull overlaps with walls/walkways/buildings %d %s; world %d bodies %d boxes; control '%s')" % [
		"PASS" if ok else "FAIL", ft.turrets.size(), str(ids), "ok" if count_ok else "FAIL", " | ".join(rows), "ok" if pos_ok else "FAIL", crew, hits, str(what.slice(0, 6)), world_bodies, world_shapes, FTL.control()])


func _gate_fire() -> void:
	await _setup()
	if ft == null:
		print("FT-FIRE: FAIL (no turret node)")
		return
	var targets: Array = []
	for t in ft.turrets:
		for k in 2:
			var s := Soldier.new()
			s.name = "Grunt_%s_%d" % [String(t.vid), k]
			game.add_child(s)
			s.global_position = (t.root as Node3D).global_position + Vector3(260.0, 0.0, float(k) * 6.0 - 3.0)
			game.soldiers.soldiers.append(s)
			targets.append(s)
	var craft := Node3D.new()
	craft.name = "Spirit_stub"
	craft.set_meta("craft", true)
	craft.set_meta("hp", 400.0)
	game.add_child(craft)
	craft.global_position = Vector3(700, 160, -300)
	var sh := Ship.new()
	sh.c = craft
	sh.vel = Vector3(0, 0, 55)
	surv.ships.append(sh)
	for f in 60 * 10:
		craft.global_position += sh.vel / 60.0
		await physics_frame
	var shots: Array = []
	var each := true
	for t in ft.turrets:
		shots.append("%s %d" % [String(t.vid), int(t.shots)])
		if int(t.shots) < 1:
			each = false
	var hurt := 0
	for s in targets:
		if float(s.taken) > 0.0:
			hurt += 1
	var air: float = float(craft.get_meta("taken", 0.0))
	var bs: Dictionary = ft.stats
	if OS.get_environment("FT_DEBUG") != "":
		for a in game.fx.at: print("impact ", a)
		for sd in targets: print("soldier ", sd.global_position, " taken ", sd.taken)
	var ok := each and hurt >= 1 and air > 0.0 and int(ft.fstats.shots_air) > 0 and int(ft.fstats.shots_ground) > 0
	print("FT-FIRE: %s (10 s: shots %s; air shots %d, ground shots %d; Amalgam soldiers hurt %d/%d (heavy bursts %d, kills %d); craft took %.0f (flak %d, hull %d); tracers peak %d last %s; LOS blocked %d; control '%s' basegun '%s')" % [
		"PASS" if ok else "FAIL", ", ".join(shots), int(ft.fstats.shots_air), int(ft.fstats.shots_ground), hurt, targets.size(), int(bs.hits_heavy), int(bs.kills), air,
		int(bs.flak_aa), int(bs.hits_aa), int(bs.tracers_peak), str(ft.last_tracer), int(ft.fstats.blocked_los), FTL.control(), OS.get_environment("REACH_BASEGUN_CONTROL")])


class DirStub extends RefCounted:
	var game: Node = null


class Shooter extends RefCounted:
	var team := "cov"
	var id := 501


func _gate_damage() -> void:
	await _setup()
	if ft == null:
		print("FT-DAMAGE: FAIL (no turret node)")
		return
	var t: Dictionary = ft.turrets[0]
	var body: StaticBody3D = t.body
	var hp0: float = t.hp
	var a := VehDmg.damage(game, body, 300.0, "heavy", {"team": "cov", "id": 9, "label": "Gauge"})
	var friendly := VehDmg.damage(game, body, 300.0, "heavy", {"team": "unsc", "id": 1, "label": "Gauge"})
	var d := DirStub.new()
	d.game = game
	var hp1: float = t.hp
	var rr := VehDmg.soldier_round(d, body, 40.0, Shooter.new(), true)
	var hp2: float = t.hp
	VehDmg.splash(game, (t.root as Node3D).global_position + Vector3(4, 1, 0), 7.0, 200.0, "blast", {"team": "cov", "id": 9, "label": "Gauge bomb"})
	var hp3: float = t.hp
	# below 30% hp: it keeps firing (Claude1 ruling 8 Dec: no partial-disable state)
	VehDmg.damage(game, body, hp3 - float(t.max) * 0.25, "heavy", {"team": "cov", "id": 9, "label": "Gauge"})
	var st_d := String(t.state)
	var s0: int = int(t.shots)
	var g := Soldier.new()
	game.add_child(g)
	g.global_position = (t.root as Node3D).global_position + Vector3(200, 0, 0)
	game.soldiers.soldiers.append(g)
	for f in 120:
		await physics_frame
	var fires := int(t.shots) > s0
	VehDmg.damage(game, body, 100000.0, "heavy", {"team": "cov", "id": 9, "label": "Gauge"})
	var st_w := String(t.state)
	var wshapes := body.get_shape_owners().size()
	var other: Dictionary = ft.turrets[1]
	var ok := absf((hp0 - hp1) - 300.0) < 0.01 and friendly == 0.0 and rr and absf((hp1 - hp2) - 12.0) < 0.01 and hp3 < hp2 and st_d == "intact" and fires and st_w == "wreck" and wshapes == 1 and float(t.hp) == 0.0 and String(other.state) == "intact" and VehDmg.visuals > 0
	print("FT-DAMAGE: %s (heavy 300 -> %.0f taken; friendly %.0f; soldier round 40 small -> %.1f (armor 0.3), handled %s; burst 4 m off -> %.1f taken; at 25%% hp state %s (want intact), still firing %s; wreck %s (hull shapes %d, wreck burst %d); other turret %s; control '%s')" % [
		"PASS" if ok else "FAIL", hp0 - hp1, friendly, hp1 - hp2, str(rr), hp2 - hp3, st_d, str(fires), st_w, wshapes, VehDmg.visuals, String(other.state), FTL.control()])


func _gate_los() -> void:
	await _setup()
	if ft == null:
		print("FT-LOS: FAIL (no turret node)")
		return
	var space := game.get_world_3d().direct_space_state
	var ground_rid := (game.get_node("Ground") as StaticBody3D).get_rid()
	var rows: Array = []
	var ok := true
	var arc := 45.0
	if red == "inside":   # red: each turret 8 m west, inside its own wall ring: the ring must stop the low outward rays
		for t in ft.turrets:
			(t.root as Node3D).global_position += Vector3(-8.0, 0, 0)
		for i in 2:
			await physics_frame
	for t in ft.turrets:
		var mp: Vector3 = (t.muzzle as Node3D).global_position
		var ex: Array[RID] = [(t.body as StaticBody3D).get_rid(), (t.head_body as StaticBody3D).get_rid(), ground_rid]
		var own := 0          ## rays in the outward half stopped by the fortress's own wall ring (walls, walkways, posts): must be 0
		var arc_n := 0
		var arc_blk := 0      ## rays inside the main arc (east +-arc) stopped by anything
		var half_n := 0
		var by: Dictionary = {}
		var near := 0         ## rays stopped within 60 m of the muzzle (walls, posts, the other turret): must be 0
		var clear_az: Array = []
		for az in range(-90, 91, 5):
			var all_clear := true
			var a := deg_to_rad(float(az))
			var dir := Vector3(cos(a), 0, sin(a))   # az 0 = east (outward)
			var tos: Array = []
			for el in [0.0, 10.0, 30.0, 60.0]:
				tos.append(mp + (dir * cos(deg_to_rad(el)) + Vector3.UP * sin(deg_to_rad(el))) * 300.0)
			for dist in [40.0, 80.0, 150.0, 300.0]:   # a soldier's chest on the ground
				tos.append(Vector3(mp.x, 0.9, mp.z) + dir * dist)
			for to in tos:
				half_n += 1
				var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(mp, to, 1, ex))
				var inarc := absf(float(az)) <= arc
				if inarc:
					arc_n += 1
				if h.is_empty():
					continue
				all_clear = false
				if mp.distance_to(h.position) < 60.0:
					near += 1
				var nm := String((h.collider as Node).name)
				by[nm] = int(by.get(nm, 0)) + 1
				if nm == "AnvilRing_firebase_command":
					own += 1
				if inarc:
					arc_blk += 1
			if all_clear:
				clear_az.append(az)
		var span := 0   # the clear arc that holds az 0 (east), degrees
		if clear_az.has(0):
			var lo := 0
			var hi := 0
			while clear_az.has(lo - 5): lo -= 5
			while clear_az.has(hi + 5): hi += 5
			span = hi - lo
		var mine := own == 0 and span >= 45
		ok = ok and mine
		rows.append("%s muzzle y %.2f: outward half rays %d, stopped by its own wall ring %d, stopped within 60 m %d (neighbour hexes' walls); clear arc through east %d deg; east +-%d deg stopped %d/%d (neighbouring buildings 100-300 m out); azimuths clear on all 8 rays %s; stopped by %s" % [String(t.vid), mp.y, half_n, own, near, span, int(arc), arc_blk, arc_n, _ranges_txt(clear_az), str(by)])
	print("FT-LOS: %s (%s)" % ["PASS" if ok else "FAIL", " | ".join(rows)])


func _ranges_txt(a: Array) -> String:
	var out: Array = []
	var i := 0
	while i < a.size():
		var j := i
		while j + 1 < a.size() and int(a[j + 1]) == int(a[j]) + 5:
			j += 1
		out.append("%d..%d" % [int(a[i]), int(a[j])])
		i = j + 1
	return ", ".join(out)


## the player body (r 0.35, 1.9 m, 4.5 m/s, 45 deg, snap 0.5: Claude1's player numbers) walked into and along every face and wedge round each turret
func _gate_walk() -> void:
	await _setup()
	var arm := "turrets on"
	if ft == null:
		print("FT-WALK: FAIL (no turret node)")
		return
	if OS.get_environment("FT_WALK_ARM") == "box":   # control arm: the turret's hulls swapped for one plain box of its footprint (a shape that never locks)
		arm = "control: plain 4.2 x 3.3 x 4.45 m box in each turret's place"
		for t in ft.turrets:
			var tb: StaticBody3D = t.body
			for ow in tb.get_shape_owners():
				tb.remove_shape_owner(ow)
			(t.head_body as StaticBody3D).collision_layer = 0
			var bx := BoxShape3D.new()
			bx.size = Vector3(4.22, 3.28, 4.45)
			var ow2 := tb.create_shape_owner(tb)
			tb.shape_owner_add_shape(ow2, bx)
			tb.shape_owner_set_transform(ow2, Transform3D(Basis(), Vector3(0, 1.64, 0)))
	if OS.get_environment("FT_WALK_KEEP") != "":   # diagnosis arm: keep only these pedestal hull slabs (comma list of indices)
		var keep: Array = Array(OS.get_environment("FT_WALK_KEEP").split(",")).map(func(x): return int(x))
		arm = "diag: slabs %s only" % str(keep)
		for t in ft.turrets:
			var tb: StaticBody3D = t.body
			var owners := tb.get_shape_owners()
			for i in owners.size():
				if not keep.has(i):
					tb.remove_shape_owner(owners[i])
	if red == "blade":   # red: a 5 cm upright convex panel beside each turret (a known lock-maker on Godot Physics: Mammoth GB3c)
		for t in ft.turrets:
			var b := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var cv := ConvexPolygonShape3D.new()
			cv.points = PackedVector3Array([Vector3(-0.025, 0, -1.5), Vector3(0.025, 0, -1.5), Vector3(-0.025, 0, 1.5), Vector3(0.025, 0, 1.5), Vector3(-0.025, 1.2, -1.5), Vector3(0.025, 1.2, -1.5), Vector3(-0.025, 1.2, 1.5), Vector3(0.025, 1.2, 1.5)])
			cs.shape = cv
			b.add_child(cs)
			game.add_child(b)
			b.global_position = (t.root as Node3D).global_position + Vector3(7.0, 0, 0)
	for i in 2:
		await physics_frame
	var body := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	cs.shape = cap
	cs.position = Vector3(0, 0.95, 0)
	body.add_child(cs)
	body.floor_max_angle = deg_to_rad(45.0)
	body.floor_snap_length = 0.5
	game.add_child(body)
	var walks := 0
	var locks: Array = []
	var stuck_in := 0
	for t in ft.turrets:
		var c: Vector3 = (t.root as Node3D).global_position
		var v0 := Vector3(c.x - 2.75, 0, c.z)   # the wall corner (vertex)
		var targets: Array = [c]
		for k in 12:   # points round the pedestal skirt and along the wedge between its back and the two walls
			var a := TAU * float(k) / 12.0
			targets.append(c + Vector3(cos(a), 0, sin(a)) * 2.4)
		for s in [-1.0, 1.0]:
			for dd in [0.6, 1.2, 2.0, 3.0]:
				targets.append(v0 + Vector3(0.7, 0, s * dd))
		if red == "blade":
			targets.append(c + Vector3(7.0, 0, 1.5))
			targets.append(c + Vector3(7.0, 0, -1.5))
		for k in 24:
			var a := TAU * float(k) / 24.0
			var start: Vector3 = c + Vector3(cos(a), 0, sin(a)) * 9.0
			if cos(a) < -0.35:
				continue   # inside the wall ring (the turret is outside it; the walk-round inside is unchanged: FT-PLACE hull overlaps = 0)
			for tg in targets:
				walks += 1
				body.global_position = start + Vector3(0, 0.05, 0)
				body.velocity = Vector3.ZERO
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.transform = Transform3D(Basis(), body.global_position + Vector3(0, 0.96, 0))
				q.exclude = [body.get_rid()]
				if not game.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
					stuck_in += 1
					continue
				for f in 150:
					var to: Vector3 = (tg as Vector3) - body.global_position
					to.y = 0
					var hv := to.normalized() * 4.5 if to.length() > 0.2 else Vector3.ZERO
					body.velocity = Vector3(hv.x, body.velocity.y - 9.8 / 60.0 if not body.is_on_floor() else 0.0, hv.z)
					body.move_and_slide()
				# lock test: from where it stopped, walk 0.5 s in each of 8 flat directions; a direction is free when the body gets >= 0.25 m.
				# Pressed on a flat face 5 of 8 are free; a lock (the sharp-edge kind) leaves only straight back. Locked = 2 or fewer free.
				var stop := body.global_transform
				var free := 0
				for k2 in 8:
					var a2 := TAU * float(k2) / 8.0
					body.global_transform = stop
					body.velocity = Vector3.ZERO
					for f2 in 30:
						body.velocity = Vector3(cos(a2) * 4.5, body.velocity.y - 9.8 / 60.0 if not body.is_on_floor() else 0.0, sin(a2) * 4.5)
						body.move_and_slide()
					if Vector2(body.global_position.x - stop.origin.x, body.global_position.z - stop.origin.z).length() >= 0.25:
						free += 1
				body.global_transform = stop
				if free <= 2:
					locks.append("%s from %d deg to %s: free %d/8 at %s" % [String(t.vid), int(rad_to_deg(a)), str(((tg as Vector3) - c).snapped(Vector3(0.1, 0.1, 0.1))), free, str((body.global_position - c).snapped(Vector3(0.01, 0.01, 0.01)))])
	var ok := locks.is_empty()
	print("FT-WALK: %s (%s: %d walks (24 starts 9 m out x %d targets per turret, 2.5 s each), locks %d %s; starts inside a solid skipped %d; red '%s')" % [
		"PASS" if ok else "FAIL", arm, walks, 1 + 12 + 8 + (2 if red == "blade" else 0), locks.size(), str(locks.slice(0, 6)), stuck_in, red])


## Amalgam AI targets (Claude1 ruling 8 Dec 12:28Z): the director/brain stand-ins carry the patched hook lines; the worker list holds no turret, so a
## turret reaches a soldier only through the hooks. East soldier 100 m out (in range, clear sight) must pick a turret; a soldier 300 m out (beyond
## ai_sight_m) and a UNSC soldier must not; a wrecked turret leaves the list. Red: REACH_FORTTURRET_CONTROL=noaitarget -> FAIL.
func _gate_ai() -> void:
	await _setup()
	if ft == null:
		print("FT-AI: FAIL (no turret node)")
		return
	var Dir = load("res://tests/v68/fortturret/ai_dir_stub.gd")
	var Br = load("res://tests/v68/fortturret/ai_brain_stub.gd")
	var dd = Dir.new()
	dd.game = game
	if OS.get_environment("FT_AI_ARM") == "othergame":   # ADD2 arm: the director's game is not the node survival tagged (one PC suspect for offered 0)
		var other := Node3D.new()
		other.name = "OtherGame"
		root.add_child(other)
		dd.game = other
	var decoys := 0
	if OS.get_environment("FT_AI_ARM") == "crowd":   # CS1 ADD5 arm (PC 01:08Z: near hook ran, nothing added): 12 UNSC soldiers 20-60 m nearer the grunt than the turrets
		for k in 12:
			var u := Soldier.new()
			u.team = "unsc"
			u.set_meta("ft_decoy", true)
			game.add_child(u)
			u.global_position = (ft.turrets[0].root as Node3D).global_position + Vector3(80.0 - 15.0 - 3.5 * float(k), 0, 8.0)
			dd.soldiers.append(u)
			decoys += 1
	var rows: Array = []
	var res := {}
	# CS1 ADD7b: each soldier faces the fortress (soldier.gd: rotation.y = atan2(-want.x, -want.z), forward = want), as a grunt that has come to
	# fight it; "away80" faces the other way (the ADD4-7 probe's yaw, PC 04:11Z) and must not pick it, exactly as it would not see a soldier there.
	for spec in [["east80", "cov", Vector3(80, 0, 0)], ["east100", "cov", Vector3(100, 0, 0)], ["east300", "cov", Vector3(300, 0, 0)], ["unsc80", "unsc", Vector3(80, 0, 0)], ["away80", "cov", Vector3(80, 0, 0)]]:   # CS1 ADD7: 80 m inside the soldiers' 90 m sight; 100 m past it
		var g := Soldier.new()
		g.team = String(spec[1])
		game.add_child(g)
		g.global_position = (ft.turrets[0].root as Node3D).global_position + (spec[2] as Vector3)
		var dv := spec[2] as Vector3   # grunt minus turret
		g.rotation.y = atan2(-dv.x, -dv.z) if spec[0] == "away80" or OS.get_environment("FT_AI_FACE") == "old" else atan2(dv.x, dv.z)   # FT_AI_FACE=old: every row with the ADD4-7 probe yaw (repro arm)
		dd.ray_budget = 64
		var b = Br.new()
		b.d = dd
		b.s = g
		b._perceive()
		var obj = dd.target_by_id(b.target_id) if b.target_id != -1 else null
		res[spec[0]] = b.target_id
		rows.append("%s picks %d (%s)" % [spec[0], b.target_id, "turret " + str(obj.idx) if obj != null and obj.get("idx") != null else "none"])
		g.queue_free()
	var in_list: int = dd._enemies_of_build("cov").filter(func(e): return e.has_method("ft_sees")).size()
	VehDmg.damage(game, ft.turrets[0].body, 100000.0, "heavy", {"team": "cov", "id": 9, "label": "Gauge"})
	var after: int = dd._enemies_of_build("cov").filter(func(e): return e.has_method("ft_sees")).size()
	# parity (no turret-only rule): the same grunt at the same spot, a UNSC soldier standing where turret v0's chest is: seen when facing it, not when facing away
	var par: Array = []
	for face in ["toward", "away"]:
		var g := Soldier.new()
		game.add_child(g)
		var t0: Vector3 = (ft.turrets[0].root as Node3D).global_position
		g.global_position = t0 + Vector3(80, 0, 0)
		g.rotation.y = atan2(80.0, 0.0) if face == "toward" else atan2(-80.0, 0.0)
		var u := Soldier.new()
		u.team = "unsc"
		game.add_child(u)
		u.global_position = t0 + Vector3(0, 1.2, 0)
		var b = Br.new()
		b.d = dd
		b.s = g
		dd.ray_budget = 64
		var tgt = dd.target_by_id(-1100)
		var st: bool = b._can_see(u)
		var tt: bool = tgt != null and b._can_see(tgt)
		par.append("%s: soldier %s, turret %s" % [face, str(st), str(tt)])
		res["par_" + face] = [st, tt]
		g.queue_free()
		u.queue_free()
	rows.append("same spot, soldier vs turret seen [%s]" % "; ".join(par))
	for l in load("res://fps/v68/fortturret/fortturret.gd").ai_log:
		print("FT-AI5 " + str(l))
	var ok: bool = int(res.east80) in [-1100, -1101] and int(res.east100) == -1 and int(res.east300) == -1 and int(res.unsc80) == -1 and int(res.away80) == -1 and res.par_toward == [true, true] and res.par_away == [false, false] and in_list == 2 and after == 1
	print("FT-AI: %s (%s; Amalgam enemy list turrets %d, after turret 0 wrecked %d; offered to soldiers %d; control '%s'; arm '%s' (decoys %d); hook calls %s)" % ["PASS" if ok else "FAIL", "; ".join(rows), in_list, after, int(ft.fstats.get("ai_offered", 0)), FTL.control(), OS.get_environment("FT_AI_ARM"), decoys, JSON.stringify(load("res://fps/v68/fortturret/fortturret.gd").get("ai_diag"))])


## Kill credit (Claude1 8 Dec 12:36Z): a heavy round from v16 kills a grunt: the kill is v16's (its stats, the soldier's killer id -1101, the end-screen
## line), not v0's. The turrets' own scan is held (physics off) and the round is stepped through the real _tick_rounds -> _hit -> _explode path.
## Red: REACH_FORTTURRET_CONTROL=onecredit (the v1 rule: everything to the first turret) -> FAIL.
func _gate_credit() -> void:
	await _setup()
	if ft == null:
		print("FT-CREDIT: FAIL (no turret node)")
		return
	ft.set_physics_process(false)
	var t1: Dictionary = ft.turrets[1]
	var g := Soldier.new()
	game.add_child(g)
	g.global_position = (t1.root as Node3D).global_position + Vector3(200, 0, 0)
	game.soldiers.soldiers.append(g)
	await physics_frame
	var mz: Vector3 = (t1.muzzle as Node3D).global_position
	var c: Dictionary = FTL.val("ground", {})
	var sp := float(c.get("speed_mps", 420.0))
	var dir := (g.global_position + Vector3(-2.0, 0.0, 0.0) - mz).normalized()   # the ground 2 m short of it (a straight round: the burst does it)
	ft.rounds.append({"p": mz, "v": dir * sp, "left": 2.0, "kind": "heavy", "cfg": c, "ft": 1})
	for f in 180:
		ft._tick_rounds(1.0 / 60.0)
		await physics_frame
		if not g.alive:
			break
	if OS.get_environment("FT_DEBUG") != "":
		print("credit dbg: rounds left %d, hits_heavy %d, g taken %.1f, mz %s g %s" % [ft.rounds.size(), int(ft.stats.get("hits_heavy", 0)), g.taken, str(mz), str(g.global_position)])
	var out := PackedStringArray()
	load("res://fps/v68/fortturret/fortturret.gd").end_line(surv, out)
	var ek: int = load("res://fps/v68/fortturret/fortturret.gd").end_kills(surv)
	var line := out[0] if out.size() > 0 else ""
	var ok: bool = not g.alive and int(t1.kills) == 1 and int(ft.turrets[0].kills) == 0 and g.last_sid == -1101 and g.last_gun == "fortturret_v16" and line.contains("v16 1 kills") and ek == 1
	print("FT-CREDIT: %s (grunt 200 m east of v16, one v16 heavy round: dead %s; kills v0 %d, v16 %d; killer id %d gun '%s'; end screen '%s', base-gun kills +%d; control '%s')" % ["PASS" if ok else "FAIL", str(not g.alive), int(ft.turrets[0].kills), int(t1.kills), g.last_sid, g.last_gun, line, ek, FTL.control()])


func _gate_hooks() -> void:
	var stub := FileAccess.open("res://fps/v58/vehdmg_v58.gd", FileAccess.READ).get_as_text().split("\n")
	var f := FileAccess.open(patched, FileAccess.READ)
	if f == null:
		print("FT-HOOKS: FAIL (no patched vehdmg at %s)" % patched)
		return
	var real := f.get_as_text().split("\n")
	var want: Array = []
	for l in real:
		if l.contains("V68 FORTTURRET"):
			want.append(l)
	var have := 0
	for l in want:
		if stub.has(l):
			have += 1
	# the soldier AI hooks (Claude1 ruling 8 Dec): patched director.gd / brain.gd lines vs the AI stand-ins
	var root := patched.get_base_dir().get_base_dir().get_base_dir()   # <patched>/fps/v58/vehdmg_v58.gd -> <patched>
	var ai_want := 0
	var ai_have := 0
	for pair in [["fps/merge02/director.gd", "res://tests/v68/fortturret/ai_dir_stub.gd"], ["fps/merge02/brain.gd", "res://tests/v68/fortturret/ai_brain_stub.gd"], ["fps/v67/survival/survend.gd", "res://tests/v68/fortturret/end_stub.gd"]]:
		var pf := FileAccess.open(root + "/" + pair[0], FileAccess.READ)
		if pf == null:
			continue
		var st := FileAccess.open(pair[1], FileAccess.READ).get_as_text().split("\n")
		for l in pf.get_as_text().replace("\r", "").split("\n"):
			if l.contains("V68 FORTTURRET"):
				ai_want += 1
				if st.has(l):
					ai_have += 1
	var ok := want.size() == 5 and have == 5 and ai_want == 8 and ai_have == 8
	print("FT-HOOKS: %s (patched vehdmg_v58.gd FORTTURRET lines %d, the same lines in the stand-in %d; patched director.gd + brain.gd + survend.gd lines %d, in the stand-ins %d)" % ["PASS" if ok else "FAIL", want.size(), have, ai_want, ai_have])


## FT-AICROWD (CS1 ADD5 check, Claude1 6252450701): the near_add move only gets a turret CONSIDERED; the pick stays brain.gd's score order. 8 grunts
## 100 m east of v0, 12 Marines between them and the fortress (40-70 m from the grunts, in clear view), brain.gd's no-worker path (every enemy, nearest
## first, 8 sight checks) and _choose_target's plain score pick, 10 Hz for 40 s. The fight: every 2 s the Marine most grunts target falls. Gate: while
## Marines stand, most grunts (>= 75 % of grunt-ticks with a target) hold Marine targets, and at least one grunt picks a turret during the run.
func _gate_aicrowd() -> void:
	await _setup()
	if ft == null:
		print("FT-AICROWD: FAIL (no turret node)")
		return
	var Dir = load("res://tests/v68/fortturret/ai_dir_score_stub.gd")
	var Br = load("res://tests/v68/fortturret/ai_brain_score_stub.gd")
	var dd = Dir.new()
	dd.game = game
	var p0: Vector3 = (ft.turrets[0].root as Node3D).global_position
	var marines: Array = []
	for k in 12:
		var u := Soldier.new()
		u.team = "unsc"
		u.id = 500 + k
		game.add_child(u)
		u.global_position = p0 + Vector3(30.0 + 2.5 * float(k), 0, -15.0 + 2.7 * float(k))
		dd.soldiers.append(u)
		marines.append(u)
	var grunts: Array = []
	var brains: Array = []
	for k in 8:
		var g := Soldier.new()
		g.team = "cov"
		g.id = 900 + k
		game.add_child(g)
		g.global_position = p0 + Vector3(100.0, 0, -14.0 + 4.0 * float(k))
		dd.soldiers.append(g)
		grunts.append(g)
		var b = Br.new()
		b.d = dd
		b.s = g
		brains.append(b)
	await physics_frame
	var now := 0.0
	var tick_m := 0
	var tick_t := 0
	var tick_none := 0
	var turret_pickers := {}
	var first_turret_t := -1.0
	var fell := 0
	var share_at: Array = []
	while now < 40.0:
		now += 0.1
		for b in brains:
			b.perceive(now)
			b.choose(now)
		var alive_m := 0
		for m in marines:
			if m.alive: alive_m += 1
		var on_m := 0
		var on_t := 0
		for b in brains:
			if b.target_id <= -1100 and b.target_id > -1200:
				on_t += 1
				turret_pickers[int(b.s.id)] = true
				if first_turret_t < 0.0: first_turret_t = now
			elif b.target_id >= 500 and b.target_id < 600:
				on_m += 1
		if alive_m > 0:
			tick_m += on_m
			tick_t += on_t
			tick_none += brains.size() - on_m - on_t
		if absf(fmod(now, 2.0)) < 0.05 and alive_m > 0:
			var votes := {}
			for b in brains:
				if b.target_id >= 500 and b.target_id < 600: votes[b.target_id] = int(votes.get(b.target_id, 0)) + 1
			var best := -1
			for id in votes:
				if best == -1 or int(votes[id]) > int(votes[best]): best = id
			if best == -1:
				for m in marines:
					if m.alive:
						best = int(m.id)
						break
			for m in marines:
				if int(m.id) == best:
					m.alive = false
					fell += 1
			share_at.append("%.0fs %d/%d" % [now, on_m, brains.size()])
	var with_tgt := tick_m + tick_t
	var share := float(tick_m) / float(maxi(1, with_tgt))
	var cs_ := 0
	var ct_ := 0
	for b in brains:
		cs_ += b.checks_soldiers
		ct_ += b.checks_turrets
	var ok: bool = share >= 0.75 and turret_pickers.size() >= 1
	print("FT-AICROWD: %s (8 grunts 100 m out, 12 Marines 30-60 m from the fortress in view; while Marines stood: grunt-ticks on Marines %d, on turrets %d, none %d -> Marine share %.2f (>= 0.75); grunts that picked a turret during the run %d (first at %.1f s; Marines fallen %d of 12); on Marines at each fall %s; sight checks soldiers %d, turrets %d; near_moved %d; control '%s')" % [
		"PASS" if ok else "FAIL", tick_m, tick_t, tick_none, share, turret_pickers.size(), first_turret_t, fell, ", ".join(share_at.slice(0, 12)), cs_, ct_,
		int(load("res://fps/v68/fortturret/fortturret.gd").ai_diag.get("near_moved", 0)), FTL.control()])


## CS1 ADD9 (underfire_v68) stand-in gate. Real fortturret.gd rounds (_tick_rounds -> _hit -> _explode, the ADD9 round-end check) and the real
## underfire.gd; the soldiers' brain is the copied stand-in (ai_brain_uf_stub.gd). Arms, each grunt 300 m out from v0 (3x the soldiers' 90 m sight):
##   near: one v0 heavy round whose line passes 2 m beside his chest and ends 60 m past him (no burst near him);
##   hit: one v0 heavy round into the sand 2 m short of him (the burst hits him; he is held alive);
##   wide: a round 6 m beside him (outside near_m 3: nothing);
## then: the belief must be at the TURRET (not the burst), within 2 s of the shot; the brain's fire gates hold at 300 m; 10 s later the belief is gone.
class UfDir extends RefCounted:
	var soldiers: Array = []
	var clock := 0.0
	var events: Array = []
	var ft_node = null
	func emit(id, kind: String, data: Dictionary) -> void:
		events.append([clock, id, kind, data])
	func target_by_id(tid: int):
		return load("res://fps/v68/fortturret/fortturret.gd").ai_target(null, tid) if tid <= -1100 and tid > -1200 else null


class UfSoldier extends Node3D:
	var alive := true
	var team := "cov"
	var hp := 10000.0
	var id := 0
	var brain = null
	var taken := 0.0
	func take_damage(amount: float, part: String, at: Vector3, sid: int, _gun: String = "") -> float:
		if not alive: return 0.0
		taken += amount
		hp -= amount
		if brain != null:
			brain.on_damaged(at, sid, amount, part)
		return amount


func _gate_underfire() -> void:
	await _setup()
	if ft == null:
		print("FT-UNDERFIRE: FAIL (no turret node)")
		return
	ft.set_physics_process(false)
	var UFm = load("res://fps/v68/underfire/underfire.gd")
	var Br = load("res://tests/v68/fortturret/ai_brain_uf_stub.gd")
	var d := UfDir.new()
	game.soldiers = d
	game.set_meta("fortturret_v68_node", ft)
	var t0: Dictionary = ft.turrets[0]
	var tp: Vector3 = (ft.ai_targets_list[0]).chest_pos()
	var mz: Vector3 = (t0.muzzle as Node3D).global_position
	var outd := Vector3(1, 0, 0)
	var c: Dictionary = FTL.val("ground", {})
	var sp := float(c.get("speed_mps", 420.0))
	var arms := {"near": [Vector3(0, 0, -40), 2.0], "hit": [Vector3(0, 0, 0), 0.0], "wide": [Vector3(0, 0, 40), 6.0]}
	var res := {}
	var k := 0
	for arm in ["near", "hit", "wide"]:
		var g := UfSoldier.new()
		g.id = 500 + k
		k += 1
		game.add_child(g)
		g.global_position = (t0.root as Node3D).global_position + outd * 300.0 + (arms[arm][0] as Vector3)
		g.global_position.y = 0.0
		var b = Br.new()
		b.d = d
		b.s = g
		g.brain = b
		d.soldiers.append(g)
		await physics_frame
		var chest: Vector3 = g.global_position + Vector3(0, 1.0, 0)
		var side: Vector3 = (chest - mz).cross(Vector3.UP).normalized()
		var r := {"kind": "heavy", "cfg": c, "ft": 0}
		var dir: Vector3
		if arm == "hit":
			dir = (g.global_position - outd * 2.0 - mz).normalized()   # the sand 2 m short of him
			r.left = 2.0
		else:
			var aim: Vector3 = chest + side * float(arms[arm][1])
			dir = (aim - mz).normalized()
			r.left = (mz.distance_to(aim) + 60.0) / sp   # ends 60 m past him, in the air (no burst)
		r.p = mz
		r.v = dir * sp
		r.o = mz
		var shot_t: float = d.clock
		ft.rounds.append(r)
		var learned_t := -1.0
		for f in 240:
			ft._tick_rounds(1.0 / 60.0)
			d.clock += 1.0 / 60.0
			if learned_t < 0.0 and b.beliefs.has(-1100):
				learned_t = d.clock
			if ft.rounds.is_empty() and f > 10:
				break
		var bel: Dictionary = b.beliefs.get(-1100, {})
		var pos_err: float = (bel.pos as Vector3).distance_to(tp) if bel.has("pos") else -1.0
		var fire := String(b.fire_hold(ft.ai_targets_list[0]))
		res[arm] = {"learned_s": (learned_t - shot_t) if learned_t >= 0.0 else -1.0, "src": String(bel.get("src", "")), "pos_err_m": snappedf(pos_err, 0.01),
			"alert": b.alert_until > d.clock and (b.alert_dir as Vector3).normalized().dot(Vector3(tp.x - g.global_position.x, 0, tp.z - g.global_position.z).normalized()) > 0.99,
			"supp": snappedf(b.suppression, 0.01), "taken": snappedf(g.taken, 0.1), "fire_hold": fire, "dist_m": snappedf(g.global_position.distance_to((t0.root as Node3D).global_position), 0.1), "b": b}
	# decay: decay_s after each belief was learned (no new shot), it is gone and no longer his target; 0.5 s before, it is still there
	var dec := float(UFm.val("decay_s", 10.0))
	var order: Array = []
	for arm in res:
		var bb: Dictionary = (res[arm].b.beliefs as Dictionary).get(-1100, {})
		if not bb.is_empty():
			res[arm].b.target_id = -1100   # as if the brain had picked it
			order.append([float(bb.t_seen), arm])
	order.sort_custom(func(a, b): return a[0] < b[0])
	var kept_early := 0
	var gone := 0
	for o in order:
		var bz = res[o[1]].b
		d.clock = maxf(d.clock, float(o[0]) + dec - 0.5)
		UFm.tick(d.clock)
		if (bz.beliefs as Dictionary).has(-1100): kept_early += 1
		d.clock = maxf(d.clock, float(o[0]) + dec + 0.1)
		UFm.tick(d.clock)
		if not (bz.beliefs as Dictionary).has(-1100) and int(bz.target_id) == -1: gone += 1
	var ok_near: bool = res.near.learned_s >= 0.0 and res.near.learned_s <= 2.0 and res.near.src == "shot_at" and res.near.pos_err_m <= 0.5 and res.near.alert and res.near.supp > 0.0 and res.near.taken == 0.0
	var ok_hit: bool = res.hit.learned_s >= 0.0 and res.hit.learned_s <= 2.0 and res.hit.src == "shot_at" and res.hit.pos_err_m <= 0.5 and res.hit.alert and res.hit.taken > 0.0
	var ok_wide: bool = res.wide.learned_s < 0.0
	var ok_fire: bool = res.near.fire_hold != "" and res.hit.fire_hold != ""
	var ok_decay: bool = order.size() == 2 and kept_early == 2 and gone == 2
	var ok: bool = ok_near and ok_hit and ok_wide and ok_fire and ok_decay
	for arm in res: res[arm].erase("b")
	print("FT-UNDERFIRE: %s (switch %s; grunts 300 m from v0, sight 90 m not widened; near (2 m) %s; hit (burst) %s; wide (6 m) %s; fire held at 300 m %s; decay %.0f s: kept at %.1f s %d/2, gone after %d/2; arms %s; stats %s; events under_fire %d)" % [
		"PASS" if ok else "FAIL", "on" if UFm.on() else "off", str(ok_near), str(ok_hit), str(ok_wide), str(ok_fire), dec, dec - 0.5, kept_early, gone, JSON.stringify(res), JSON.stringify(UFm.stats),
		d.events.filter(func(e): return e[2] == "under_fire").size()])
