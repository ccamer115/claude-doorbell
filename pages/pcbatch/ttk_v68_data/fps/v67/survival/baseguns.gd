## J-126 C6 BASE GUNS (basegun_v67; Claude1 2 Dec 07:03Z, S2 spec C6: "Two mannable MAD guns on the existing gunner chairs: one anti-air (dropships),
## one heavy (troops). No new art."). Claude2 cloud. Fiction: a video game.
## Read in code first: the game already has two gunner chairs, combat.gd's TurretStation pair (fps/actors/turret_station.gd, kind "TURRET"). The E list
## (fps/v59/seatdoor/use_list.gd _hangar: combat.stations, prio 22, "E · Operate ...", through usegate's in_reach) seats the player, possession goes to
## TURRET mode, combat.select_station makes turrets[slot].camera current, combat.request_look turns turrets[slot].yaw/pitch, and combat.tick fires
## fire_turret(turrets[slot]) on LMB when cooldowns[turret.weapon] is 0. In the desert those chairs stood at the hangar's place and their two hull guns
## (install_mounts) sat on the Spirit / CAR hulls that the desert lowers 6 km away.
## With the switch on (and the survival run on; attached by surv.gd):
##   1. the two chairs move to Firebase Anvil (values.basegun.aa / heavy: gun_xz, the chair behind the gun on the Spire side's far side) and are named
##      "AA gun" and "Heavy gun"; nothing else of the chair changes (the same seat, the same E list, the same exit);
##   2. two ground guns are built from the existing UNSC point-defence model (fps/assets/models/turrets/unsc_pd.glb, its own Yaw/Pitch/Muzzle; no new
##      art) and put in combat.turrets in the chairs' slots, links_ready = true; if install_mounts appends its hull guns later, the bind is redone;
##   3. combat.fire_turret's first line (one marked hook) hands a base gun's shot here: the AA gun fires fast flak rounds that burst next to a dropship
##      or bomber (or hit its hull) and wear it through the crash lane (AirDmg.damage); the heavy gun fires slower explosive rounds that burst where they
##      land (Amalgam soldiers in the radius, vehicles through VEHDMG splash, a craft it hits directly);
##   4. tracers follow the standing projectile rule (Costa 28 Nov 18:07Z): thin glowing box streaks along the flight path (a MultiMesh, one draw call), so
##      they read from every side, behind the gun included; never a flat disc. The muzzle flash, recoil and shot sound are the game's own (fx, combat).
## Rounds are scripted segments (ray per tick), no physics bodies (Rule 4). All numbers in data/v67/survival_waves.json values.basegun are GUESSES.
## Switch: basegun_v67 in data/v67/survival_waves.json flags (env REACH_BASEGUN_V67=on|off wins). OFF = the chairs and guns as before, to the bit.
## OLDMODEL put-back row: force_v66 / reset (tests/operational/test_old_model.gd PUTBACK).
## RED CONTROL (REACH_BASEGUN_CONTROL): nodamage  the guns fire and their rounds land, but deal no damage: SURV-BASEGUN must FAIL.
extends Node

const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const PATH := "res://data/v67/survival_waves.json"
const GUN_GLB := "res://fps/assets/models/turrets/unsc_pd.glb"
const NODE_NAME := "SurvBaseGuns"
const KINDS := ["aa", "heavy"]

static var _on := -1
static var _control := "?"

var surv: Node = null
var game: Node = null
var combat: Node = null
var guns: Array = []          ## our turret dicts, slot 0 = AA, slot 1 = heavy (combat.turrets' shape + basegun_v67, cfg, cam_off)
var bound := false
var rounds: Array = []        ## {p, v, left, kind, cfg}
var mm: MultiMeshInstance3D = null
var last_tracer := Vector3.ZERO   ## the last tracer's box size (w, w, length) as drawn (the gate reads it; the headless renderer keeps no transforms)
var _air: Array = []          ## [craft, radius] this tick (the run's Spirits and Dragonflies in the air)
var stats := {"binds": 0, "rebinds": 0, "build_fail": "", "shots_aa": 0, "shots_heavy": 0, "hits_aa": 0, "flak_aa": 0, "hits_heavy": 0,
	"dmg_air": 0.0, "craft_downed": 0, "kills": 0, "tracers_peak": 0, "seated": 0}


# ---- switch ------------------------------------------------------------------------------------------------------------------------------------------------

static func _doc() -> Dictionary:
	var f := FileAccess.open(PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f != null else null
	return d if d is Dictionary else {}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_BASEGUN_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_doc().get("flags", {}) as Dictionary).get("basegun_v67", false)) else 0
	return _on == 1


## OLDMODEL put-back: force_v66 = the game before V67 (the chairs and their hull guns as they were); reset = read the file and env again.
static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_control = "?"


static func control() -> String:
	if _control == "?":
		_control = OS.get_environment("REACH_BASEGUN_CONTROL").strip_edges().to_lower()
	return _control


## surv.gd setup: the guns' node under the run's node. null when off.
static func attach(sv: Node) -> Node:
	if not on() or sv == null:
		return null
	var n: Node = load("res://fps/v67/survival/baseguns.gd").new()
	n.name = NODE_NAME
	sv.add_child(n)
	n.setup(sv)
	if ResourceLoader.exists(USELIST) and control() != "nochairfirst":
		load(USELIST).add(Callable(n, "_use_entries"), "basegun_v67_chair")   # pkg_3h CHAIRFIRST
	return n


## combat.gd fire_turret's first line (one marked hook): true = a base gun's shot, fired here.
static func fire(_combat: Node, turret: Dictionary) -> bool:
	if not turret.has("basegun_v67"):
		return false
	var n = turret.get("node")
	if n != null and is_instance_valid(n):
		n._fire(turret)
	return true


func cfg(kind: String) -> Dictionary:
	var b = surv.sec("basegun")
	var c = (b as Dictionary).get(kind, {})
	return c if c is Dictionary else {}


# ---- set-up and the bind -------------------------------------------------------------------------------------------------------------------------------------

func setup(sv: Node) -> void:
	surv = sv
	game = sv.game
	_tracer_drawer()
	surv.say("SURVIVAL BASEGUN: on (AA at %s, heavy at %s, control '%s')" % [str(cfg("aa").get("gun_xz", [])), str(cfg("heavy").get("gun_xz", [])), control()])


func _stolen() -> bool:
	if combat == null or not is_instance_valid(combat):
		return true
	var t: Array = combat.turrets
	return t.size() != guns.size() or (guns.size() == 2 and not (is_same(t[0], guns[0]) and is_same(t[1], guns[1])))


func _bind() -> void:
	combat = game.get("combat")
	if combat == null or not is_instance_valid(combat) or combat.get("stations") == null or (combat.stations as Array).size() < 2:
		return
	if guns.is_empty():
		for i in 2:
			var g := _make_gun(i, String(KINDS[i]))
			if g.is_empty():
				return
			guns.append(g)
	for i in 2:
		_place_chair(combat.stations[i], guns[i])
	combat.turrets.clear()
	for g in guns:
		combat.turrets.append(g)
	combat.links_ready = true
	for g in guns:
		if not (combat.cooldowns as Dictionary).has(String(g.weapon)):
			combat.cooldowns[String(g.weapon)] = 0.0
	if bound:
		stats.rebinds = int(stats.rebinds) + 1
	stats.binds = int(stats.binds) + 1
	bound = true
	if combat.selected_station != null and game.get("possession") != null and String(game.possession.mode) == "TURRET":
		combat.select_station(combat.selected_station)


func _gun_pos(kind: String) -> Vector3:
	var p: Vector3 = surv.xz(cfg(kind).get("gun_xz", [0, 0]))
	p.y = Terrain.height_at(p.x, p.z) + float(cfg(kind).get("lift_m", 0.0))
	return p


## the way a gun faces at rest: toward the Spire (where the ships come from)
func _rest_dir(at: Vector3) -> Vector3:
	var S: Vector3 = surv.xz(surv.val("spire", [4240, 4240]))
	var d := Vector3(S.x - at.x, 0, S.z - at.z)
	return d.normalized() if d.length() > 1.0 else Vector3.FORWARD


func _make_gun(slot: int, kind: String) -> Dictionary:
	if not ResourceLoader.exists(GUN_GLB):
		stats.build_fail = "no " + GUN_GLB
		return {}
	var model: Node3D = (load(GUN_GLB) as PackedScene).instantiate()
	model.name = "SurvBaseGun_%s" % kind
	add_child(model)
	var yaw: Node3D = model.find_child("Yaw", true, false)
	var pitch: Node3D = model.find_child("Pitch", true, false)
	var muzzle: Node3D = model.find_child("Muzzle", true, false)
	if yaw == null or pitch == null or muzzle == null:
		stats.build_fail = "no Yaw/Pitch/Muzzle in " + GUN_GLB
		model.queue_free()
		return {}
	var c := cfg(kind)
	var p := _gun_pos(kind)
	var fwd := _rest_dir(p)
	model.global_transform = Transform3D(Basis(Vector3.UP, atan2(-fwd.x, -fwd.z)).scaled(Vector3.ONE * float(c.get("scale", 1.0))), p)
	var box := _bounds(model)
	var cam := Camera3D.new()
	cam.name = "BaseGunCamera"
	cam.fov = float(c.get("fov", 58.0))
	cam.near = 0.3
	cam.far = float(load("res://fps/bridge/merged_cfg.gd").far)
	cam.top_level = true   # the camera follows the pitch node without its scale
	add_child(cam)
	var off := Vector3(0.0, box.size.y * 0.5 + float(c.get("cam_up_m", 1.5)), maxf(box.size.x, box.size.z) * 0.5 + float(c.get("cam_back_m", 3.0)))
	var t := {"model": model, "yaw": yaw, "pitch": pitch, "muzzle": muzzle, "camera": cam, "owner": "base", "target": "cov", "mount": {},
		"weapon": "base_" + kind, "basegun_v67": kind, "cfg": c, "cam_off": off, "node": self, "slot": slot}
	combat.aim_at(t, p + fwd * 600.0 + Vector3(0, 600.0 * tan(deg_to_rad(float(c.get("rest_pitch_deg", 8.0)))), 0))
	_cam_follow(t)
	return t


func _bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = mi.global_transform * mi.mesh.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out if not first else AABB(n.global_position, Vector3(3, 3, 3))


## the existing chair, moved behind its gun (operator facing the gun: the chair's console is its -Z), renamed; the seat code is the chair's own
func _place_chair(st: Node, g: Dictionary) -> void:
	var c: Dictionary = g.cfg
	var gp: Vector3 = (g.model as Node3D).global_position
	var fwd := _rest_dir(gp)
	var side := Vector3(-fwd.z, 0, fwd.x)
	var p := gp - fwd * float(c.get("chair_back_m", 7.0)) + side * float(c.get("chair_side_m", 0.0))
	p.y = Terrain.height_at(p.x, p.z)
	(st as Node3D).global_transform = Transform3D(Basis(Vector3.UP, atan2(-fwd.x, -fwd.z)), p)
	if control() != "noclear":   # pkg_3d: the chair's boarding point must be standable (the AA chair's was inside base collision: the body was pushed 8.3 m off, laptop 3 Dec)
		var q := _clear_spot(st, p)
		if q.distance_to(p) > 0.01:
			stats.chair_moved = int(stats.get("chair_moved", 0)) + 1
			stats["chair_moved_m_%s" % String(g.basegun_v67)] = snappedf(q.distance_to(p), 0.1)
			(st as Node3D).global_transform = Transform3D(Basis(Vector3.UP, atan2(-fwd.x, -fwd.z)), q)
	(st as Node3D).reset_physics_interpolation()
	st.display_name = String(c.get("label", "Base gun"))
	if st.get("operator_label") != null and st.operator_label != null:
		st.operator_label.text = String(c.get("chair_text", "BASE GUN · E"))


func _cam_follow(g: Dictionary) -> void:
	var pitch: Node3D = g.pitch
	var b := pitch.global_basis.orthonormalized()
	(g.camera as Camera3D).global_transform = Transform3D(b, pitch.global_position + b * (g.cam_off as Vector3))


# ---- the tick ------------------------------------------------------------------------------------------------------------------------------------------------

func _process(_dt: float) -> void:
	for g in guns:
		_cam_follow(g)


func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game):
		return
	if not bound or _stolen():
		_bind()
	if surv.paused():
		return
	_recheck(dt)
	if game.get("possession") != null and String(game.possession.mode) == "TURRET" and game.possession.seat != null and combat != null and combat.stations.has(game.possession.seat):
		stats.seated = int(stats.seated) + 1
	_air_list()
	_tick_rounds(dt)
	_draw_tracers()


func _air_list() -> void:
	if load("res://fps/v68/survnet/survnet.gd").air_list(self):   # V68 SURVNET: on a mirror the air list is every craft shown
		return
	_air.clear()
	var r: Dictionary = surv.sec("basegun").get("air_r_m", {})
	for p in surv.ships:
		if p.busy() and p.c != null and (p.c as Node3D).visible:
			_air.append([p.c, float(r.get("spirit", 12.0))])
	for b in surv.bombers:
		if b.busy() and b.c != null and (b.c as Node3D).visible:
			_air.append([b.c, float(r.get("dragonfly", 6.0))])


func _fire(t: Dictionary) -> void:
	var c: Dictionary = t.cfg
	var kind := String(t.basegun_v67)
	var muzzle: Node3D = t.muzzle
	var fwd: Vector3 = -muzzle.global_basis.z.normalized()
	var spread := deg_to_rad(float(c.get("spread_deg", 0.3)))
	if spread > 0.0:
		var side := fwd.cross(Vector3.UP if absf(fwd.y) < 0.99 else Vector3.RIGHT).normalized()
		var up := side.cross(fwd).normalized()
		fwd = (fwd + side * randf_range(-spread, spread) + up * randf_range(-spread, spread)).normalized()
	var speed := float(c.get("speed_mps", 900.0))
	var origin: Vector3 = muzzle.global_position + fwd * 0.5
	rounds.append({"p": origin, "v": fwd * speed, "left": float(c.get("range_m", 2500.0)) / speed, "kind": kind, "cfg": c})
	load("res://fps/v68/survnet/survnet.gd").on_fire(self, t, rounds.back())   # V68 SURVNET: the shot drawn everywhere; a joiner's round ends in a claim
	if rounds.size() > 160:
		rounds.pop_front()
	combat.cooldowns[String(t.weapon)] = 1.0 / maxf(0.1, float(c.get("rate_hz", 4.0)))
	combat.stats.shots = int(combat.stats.shots) + 1
	stats["shots_" + kind] = int(stats["shots_" + kind]) + 1
	if game.get("fx") != null and game.fx != null:
		game.fx.muzzle(Transform3D(_look(fwd), origin), "pd")
		game.fx.recoil_turret(t.pitch)
	combat.play_sound("shot")


static func _look(dir: Vector3) -> Basis:
	return Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)


func _tick_rounds(dt: float) -> void:
	if rounds.is_empty():
		return
	if not (game is Node3D) or not (game as Node3D).is_inside_tree():
		return
	var space := (game as Node3D).get_world_3d().direct_space_state
	var ex: Array[RID] = []
	if game.get("player") != null:
		ex.append((game.player as CollisionObject3D).get_rid())
	for i in range(rounds.size() - 1, -1, -1):
		var r: Dictionary = rounds[i]
		var a: Vector3 = r.p
		var b: Vector3 = a + (r.v as Vector3) * dt
		var c: Dictionary = r.cfg
		if String(r.kind) == "aa":
			var near := _flak_near(a, b, float(c.get("flak_r_m", 6.0)))
			if not near.is_empty():
				_flak(r, near[0], near[1])
				rounds.remove_at(i)
				continue
		var q := PhysicsRayQueryParameters3D.create(a, b, int(surv.sec("basegun").get("ray_mask", 45)), ex)
		var h := space.intersect_ray(q)
		if h.is_empty():
			h = _ground_hit(a, b)   # the desert's ground collides only near the player (collide tiles); far rounds meet the height field
		if not h.is_empty():
			_hit(r, h)
			rounds.remove_at(i)
			continue
		r.left = float(r.left) - dt
		if float(r.left) <= 0.0:
			if String(r.kind) == "aa" and game.get("fx") != null and game.fx != null:
				game.fx.impact(b, -(r.v as Vector3).normalized(), false, true, 0.6)   # self-destruct puff at the end of the range
			rounds.remove_at(i)
			continue
		r.p = b


## the segment a->b against the terrain height field (no collider out there): {position, normal, collider null} or {}
func _ground_hit(a: Vector3, b: Vector3) -> Dictionary:
	var hb := Terrain.height_at(b.x, b.z)
	if b.y > hb:
		return {}
	var ha := Terrain.height_at(a.x, a.z)
	var da := a.y - ha
	var db := b.y - hb
	var t := clampf(da / maxf(da - db, 0.0001), 0.0, 1.0) if da > 0.0 else 0.0
	var p := a.lerp(b, t)
	p.y = Terrain.height_at(p.x, p.z)
	return {"position": p, "normal": Vector3.UP, "collider": null, "shape": -1}


## the nearest air target whose hull passes within its radius + flak_r of this tick's segment: [craft, burst point]
func _flak_near(a: Vector3, b: Vector3, fr: float) -> Array:
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.0001)
	for e in _air:
		var cp: Vector3 = (e[0] as Node3D).global_position
		var t := clampf((cp - a).dot(ab) / l2, 0.0, 1.0)
		var q := a + ab * t
		if q.distance_to(cp) <= float(e[1]) + fr:
			return [e[0], q]
	return []


func _src(kind: String) -> Dictionary:
	return {"team": "unsc", "id": -1000, "label": "Base AA gun" if kind == "aa" else "Base heavy gun"}


func _air_damage(craft, amount: float, kind: String, zone := "", at_local := Vector3.INF) -> void:
	if control() == "nodamage" or not AirDmg.on():
		return
	var was := AirDmg.state(craft)
	AirDmg.damage(game, craft, amount, String(surv.sec("basegun").get("air_class", "small")), _src(kind), zone, at_local)
	stats.dmg_air = float(stats.dmg_air) + amount
	if was == "ok" and AirDmg.state(craft) != "ok":
		stats.craft_downed = int(stats.craft_downed) + 1
		surv.say("SURVIVAL %s BASEGUN %s took a craft down (%s)" % [surv.mmss(surv.clock), kind, String((craft as Node).name)])


func _flak(r: Dictionary, craft, at: Vector3) -> void:
	if load("res://fps/v68/survnet/survnet.gd").flak_end(self, r, craft, at):   # V68 SURVNET: a drawn-only round / a joiner's claim
		return
	stats.flak_aa = int(stats.flak_aa) + 1
	if game.get("fx") != null and game.fx != null:
		game.fx.impact(at, -(r.v as Vector3).normalized(), false, true, 0.8)
	_air_damage(craft, float((r.cfg as Dictionary).get("damage", 45.0)), "aa")


func _hit(r: Dictionary, h: Dictionary) -> void:
	if load("res://fps/v68/survnet/survnet.gd").hit_end(self, r, h):   # V68 SURVNET: a drawn-only round / a joiner's claim
		return
	var kind := String(r.kind)
	var c: Dictionary = r.cfg
	var at: Vector3 = h.position
	var col = h.collider
	if kind == "aa":
		stats.hits_aa = int(stats.hits_aa) + 1
		if game.get("fx") != null and game.fx != null:
			game.fx.impact(at, h.normal, false, true)
		if AirDmg.is_craft(col):
			_air_damage(col, float(c.get("damage", 45.0)), "aa", AirDmg.zone_of(col, int(h.get("shape", -1))), AirDmg.piece_local(col, int(h.get("shape", -1))))
		return
	stats.hits_heavy = int(stats.hits_heavy) + 1
	if game.get("fx") != null and game.fx != null:
		game.fx.impact(at, h.normal, false, false, float(c.get("fx_scale", 1.6)))
	if AirDmg.is_craft(col):
		_air_damage(col, float(c.get("damage", 180.0)), "heavy", AirDmg.zone_of(col, int(h.get("shape", -1))), AirDmg.piece_local(col, int(h.get("shape", -1))))
	_explode(at, float(c.get("splash_r_m", 7.0)), float(c.get("damage", 180.0)))


## the heavy round's burst: Amalgam soldiers in the radius (full at the centre, 40 % at the edge), vehicles through VEHDMG splash (GUESS: VEHDMG's own
## team rule decides who it hurts, as for every other blast)
func _explode(at: Vector3, R: float, D: float) -> void:
	if control() == "nodamage":
		return
	var d = game.get("soldiers")
	if d != null:
		for s in d.soldiers:
			if not is_instance_valid(s) or not s.alive or String(s.team) != "cov":
				continue
			var dd: float = ((s as Node3D).global_position + Vector3(0, 0.9, 0)).distance_to(at)
			if dd <= R:
				s.take_damage(D * (1.0 - 0.6 * dd / R), "torso", at, -1000, "base_heavy_gun")
				if not s.alive:
					stats.kills = int(stats.kills) + 1
	VehDmg.splash(game, at, R, D, "blast", _src("heavy"), null, 0.0)


# ---- tracers (the projectile rule: a thin glowing box along the path; reads from every side, never a disc) ----------------------------------------------

func _tracer_drawer() -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	box.material = mat
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = box
	m.instance_count = 160
	m.visible_instance_count = 0
	mm = MultiMeshInstance3D.new()
	mm.name = "BaseGunTracers"
	mm.multimesh = m
	mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mm.extra_cull_margin = 16384.0
	add_child(mm)


func _draw_tracers() -> void:
	var m := mm.multimesh
	var n := mini(rounds.size(), m.instance_count)
	for i in n:
		var r: Dictionary = rounds[i]
		var c: Dictionary = r.cfg
		var dir: Vector3 = (r.v as Vector3).normalized()
		var L := float(c.get("tracer_len_m", 12.0))
		var w := float(c.get("tracer_w_m", 0.14))
		var tb := _look(dir) * Basis.from_scale(Vector3(w, w, L))
		m.set_instance_transform(i, Transform3D(tb, (r.p as Vector3) - dir * L * 0.5))
		last_tracer = Vector3(tb.x.length(), tb.y.length(), tb.z.length())
		m.set_instance_color(i, Color(String(c.get("color", "ffcf70"))) * float(c.get("glow", 2.0)))
	m.visible_instance_count = n
	stats.tracers_peak = maxi(int(stats.tracers_peak), n)


func summary() -> Dictionary:
	var s := stats.duplicate()
	s["bound"] = bound
	s["rounds"] = rounds.size()
	return s


## pkg_3d: the nearest spot (rings of 2 m, up to 12 m, 12 angles) where a standing body (capsule r 0.45, h 1.8) at the chair's boarding point overlaps
## nothing but the chair and the guns. The first clear spot wins; none clear: the asked spot (logged).
func _clear_spot(st: Node, p: Vector3) -> Vector3:
	var w3 = (st as Node3D).get_world_3d()
	if w3 == null:
		return p
	var space: PhysicsDirectSpaceState3D = w3.direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.8
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collide_with_areas = false
	var ex: Array[RID] = []
	for n in [st] + (st as Node).find_children("*", "CollisionObject3D", true, false):
		if n is CollisionObject3D:
			ex.append((n as CollisionObject3D).get_rid())
	for g in guns:
		for n in (g.model as Node).find_children("*", "CollisionObject3D", true, false):
			ex.append((n as CollisionObject3D).get_rid())
	q.exclude = ex
	var anchor_off: Vector3 = (st as Node3D).global_basis * (st.board_anchor as Vector3) if st.get("board_anchor") != null else Vector3.ZERO
	var tries: Array = [p]
	for r in [2.0, 4.0, 6.0, 8.0, 10.0, 12.0]:
		for k in 12:
			var a := TAU * float(k) / 12.0
			var c: Vector3 = p + Vector3(cos(a), 0, sin(a)) * r
			c.y = Terrain.height_at(c.x, c.z)
			tries.append(c)
	var hosts: Array = _hosts()   # pkg_3f: E at the chair must not meet a vehicle first (the E list puts a vehicle in reach ahead of a chair: the parked Shadow took the AA chair's E, laptop 3 Dec)
	for c in tries:
		var at: Vector3 = c + anchor_off
		at.y = maxf(at.y, Terrain.height_at(at.x, at.z))
		if _vehicle_near(at, hosts) != "":
			continue
		q.transform = Transform3D(Basis(), at + Vector3(0, 1.05, 0))
		if space.intersect_shape(q, 1).is_empty():
			return c
	stats.chair_blocked = int(stats.get("chair_blocked", 0)) + 1
	return p


## pkg_3g: every vehicle and craft that E can board (game.vehicles + veh58)
func _hosts() -> Array:
	var out: Array = []
	for v in (game.get("vehicles") if game.get("vehicles") != null else []) + (game.get("veh58") if game.get("veh58") != null else []):
		if v != null and is_instance_valid(v) and v.get("board_anchor") != null:
			out.append(v)
	return out


## the name of a vehicle whose boarding point (or body: a veh58 vehicle's boarding point moves to its nearest seat) is within 6 m of at; "" = none
func _vehicle_near(at: Vector3, hosts: Array) -> String:
	for v in hosts:
		var vn := v as Node3D
		if at.distance_to(vn.to_global(v.board_anchor)) < 6.0 or Vector2(at.x - vn.global_position.x, at.z - vn.global_position.z).length() < 7.0:
			return String(vn.name)
	return ""


## pkg_3g: the chairs are placed at bind (during the load); a vehicle parked or moved later (the desert row's Shadow by the AA chair, laptop 3 Dec: chairs
## moved 0 m, E still boarded the Shadow) is caught here: every 1 s, a chair whose boarding point has a vehicle within reach is placed again (the spot search).
var _recheck_t := 0.0
func _recheck(dt: float) -> void:
	_recheck_t -= dt
	if _recheck_t > 0.0 or control() == "noclear" or combat == null:
		return
	_recheck_t = 1.0
	var hosts := _hosts()
	for i in mini(2, guns.size()):
		var st: Node3D = combat.stations[i]
		if game.get("possession") != null and game.possession.seat == st:
			continue
		var at: Vector3 = st.to_global(st.board_anchor) if st.get("board_anchor") != null else st.global_position
		var who := _vehicle_near(at, hosts)
		if who != "":
			stats.chair_recheck = int(stats.get("chair_recheck", 0)) + 1
			stats["chair_recheck_by"] = who
			_place_chair(st, guns[i])


# ---- pkg_3h CHAIRFIRST ------------------------------------------------------------------------------------------------------------------------------------
## Why E at the AA chair boarded the Shadow (read from fps/v59/seatdoor/use_list.gd _hangar()): vehicles in reach are entries prio 20 (game.vehicles) and
## 21 (veh58), a gunner chair is prio 22, so any vehicle in reach wins. A veh58 vehicle's reach is not where it is parked: before the test each crewed one
## (the AI-driven Shadow) runs refresh_candidate() and, for the press, CrewV58.swap_pick(), which move its boarding point to the seat NEAREST THE PLAYER, and
## board.gd reach() grows with its speed (+2.5 m). So a crewed Shadow driving past the firebase is in reach of a body at the chair, though its parked spot
## and body are not (3g's check: '' near, 10.2 m after boarding). Fix: a use-list provider (the list's own API, UseList.add) gives the chair an entry at prio 19
## when the body is in the chair's own reach and the chair is nearer than every vehicle's boarding point: standing at the chair, E is the chair.
## Red: REACH_BASEGUN_CONTROL=nochairfirst (no provider: the old order).
const USELIST := "res://fps/v59/seatdoor/use_list.gd"

func _use_entries(g) -> Array:
	if g != game or combat == null or not bound or game.get("possession") == null or String(game.possession.mode) != "ON_FOOT":
		return []
	var UL = load(USELIST)
	var body: Node3D = game.player
	if body == null:
		return []
	var best: Node3D = null
	var best_d := INF
	for i in mini(2, guns.size()):
		var st: Node3D = combat.stations[i]
		var d := body.global_position.distance_to(st.to_global(st.board_anchor))
		if d < 4.2 and d < best_d:
			best = st
			best_d = d
	if best == null:
		return []
	for v in _hosts():
		if v.has_method("refresh_candidate"):
			v.refresh_candidate()
		if body.global_position.distance_to((v as Node3D).to_global(v.board_anchor)) < best_d:
			return []   # a vehicle's boarding point is nearer than the chair: the list's own order stands
	stats.chair_first = int(stats.get("chair_first", 0)) + 1
	return [UL.seat_entry(game, body, best, 19, "gunner", "E · Operate " + String(best.display_name))]


func _exit_tree() -> void:
	if ResourceLoader.exists(USELIST):
		load(USELIST).remove("basegun_v67_chair")
