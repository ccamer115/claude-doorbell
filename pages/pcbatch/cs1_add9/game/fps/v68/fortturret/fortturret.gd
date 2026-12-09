## V68 FORTTURRET (fortturret_v68, data/v68/fortturret.json; job CTR01-FORT, Claude1 8 Dec 11:57Z, Costa approved 11:56Z). Claude2. Fiction: a video game.
## Costa (8 Dec): "No crew needed for these auto turrets only 2 at the start for the fortress hex not at every corner."
## Astra's CTR-01 Stage 2 crewless auto turret (art read-only, copied byte for byte to assets/c2/ctr01_v68/, PROVENANCE.md): at match start the fortress hex
## (Firebase Command's wall ring in the Anvil layout) gets EXACTLY two turrets, at vertices v0 and v16 on its east side. No crew seats, no crew spawns,
## no chair, no E entry; nothing on any other corner (the wall kit's own corner posts stay as they are).
## Read in code first: the base guns (fps/v67/survival/baseguns.gd, J-126 C6) are crewed chairs; their rounds (scripted segments, Rule 4), the AA flak burst,
## the heavy round's splash (Amalgam soldiers + VEHDMG splash), AirDmg on craft, the tracers (thin glowing boxes along the path: the projectile rule) and
## the air list are what this class INHERITS and uses unchanged. What is new here is only the crew: a scan picks a target (air, Titan Beetles, Amalgam
## vehicles, Amalgam soldiers, in that order), the head turns at a slew rate, and the gun fires when the barrel is on the lead point and the line is clear.
## Placement (MEASURED, tools/place_offset.py): on the vertex itself the 4.2 m pedestal swallows the corner post, both wall ends, both corner walkway
## landings and the walkway ends (the walk-round would be cut); 2.75 m out along the corner's outward bisector it clears every kit box (0.165 m to the
## post; 2.65 m is the least that clears). Facing east (yaw 90), as Astra's illustration.
## Damage (nothing is immune, rule 21): one collision body per turret (Astra's own pedestal shape as 4 convex hulls + the head's hull on the turning head),
## marked meta fortturret_v68; VEHDMG's entry points hand a hit on it here (three marked lines in fps/v58/vehdmg_v58.gd: damage, soldier_round, splash),
## so soldiers' rounds, AI vehicle guns, grenades, Titan Beetle and bomb bursts all wear its hit points. No friendly fire (team unsc), as every vehicle.
## It fires at any hp above 0 (Claude1 ruling 8 Dec: no partial-disable state; Astra's damaged model, which has no turning head, is not used); at 0 her wreck model, with its own lower hull.
## LAN (survnet_v68): on a joiner's mirror the turrets stand and turn nothing; damage and shots are the host's (shots are not drawn on the joiner: gap).
## Amalgam AI targets (Claude1 ruling 8 Dec 12:28Z): each live turret is an AiTarget in the soldiers' enemy list (4 marked lines: director.gd _enemies_of_build
## and target_by_id, brain.gd _can_see and _perceive); their rounds hit the turret body and reach VEHDMG.soldier_round (already hooked).
## Hooks: surv.gd setup (attach) and summary (one row each). Put-back: loader.gd force_v66 / reset (tests/operational/test_old_model.gd PUTBACK row).
extends "res://fps/v67/survival/baseguns.gd"

const FT := preload("res://fps/v68/fortturret/loader.gd")
const DLoader := preload("res://sim/v66/desert/loader.gd")
const ANVIL := "res://fps/v66/desert/anvil_layout.gd"
const FT_NODE := "FortTurretsV68"
const META := "fortturret_v68"
const CSL := "res://fps/v68/cornersocket/loader.gd"   ## V68 CORNERSOCKET (cornersocket_v68): sockets at the hex corners (CS-1)
const CSN := "res://fps/v68/cornersocket/cornersocket.gd"
const UF := preload("res://fps/v68/underfire/underfire.gd")   ## CS1 ADD9 (underfire_v68): shot-at awareness (off: every call returns at once)

var turrets: Array = []          ## {vid, root, intact, far, damaged, wreck, yaw_n, pitch_n, muzzle, body, head_body, hp, max, state, yaw, pitch, target, tkind, cool, scan, last, aim_err, shots, ...}
var fstats := {"built": 0, "skipped": "", "scans": 0, "shots_air": 0, "shots_ground": 0, "targets_air": 0, "targets_ground": 0, "blocked_los": 0, "dmg_taken": 0.0,
	"hits_taken": 0, "damaged": 0, "wrecked": 0}


## surv.gd setup (one marked line, after the base guns): the two turrets, or null when the switch is off / no Anvil layout.
static func attach_ft(sv: Node) -> Node:
	if sv == null or not (FT.flag() or bool(load(CSL).on())):   # V68 CORNERSOCKET: the node also carries the turrets built on sockets (build any time)
		return null
	if not bool(load(ANVIL).on()):
		sv.say("FORTTURRET: on, but the Anvil layout is off (no fortress hex): nothing built")
		return null
	var n: Node = load("res://fps/v68/fortturret/fortturret.gd").new()
	n.name = FT_NODE
	sv.add_child(n)
	n.setup(sv)
	return n


## VEHDMG hooks: is this collider one of our turrets' bodies?
static func owns(o) -> bool:
	return o != null and o is Object and is_instance_valid(o) and (o as Object).has_meta(META)


## VEHDMG.damage / soldier_round (first lines): a hit on a turret body. Returns the hit points taken.
static func damage_body(_g, body, raw: float, cls: String, src: Dictionary) -> float:
	var n = (body as Object).get_meta(META)
	if n == null or not is_instance_valid(n):
		return 0.0
	return n.take(int((body as Object).get_meta("fortturret_idx", 0)), raw, cls, src)


## VEHDMG.splash (one line): every turret inside a burst (distance to its centre less its half size, as VEHDMG's own rule) takes its share.
static func splash_all(g, at: Vector3, radius: float, dmg: float, cls: String, src: Dictionary, direct = null, edge := 0.0) -> void:
	if g == null or not is_instance_valid(g) or not (g as Object).has_meta("fortturret_v68_node"):
		return
	var n = (g as Object).get_meta("fortturret_v68_node")
	if n == null or not is_instance_valid(n):
		return
	for i in n.turrets.size():
		var t: Dictionary = n.turrets[i]
		if String(t.state) == "wreck":
			continue
		var c: Vector3 = (t.root as Node3D).global_position + Vector3(0, 1.8, 0)
		var d := 0.0 if (direct != null and (direct == t.body or direct == t.head_body)) else maxf(0.0, c.distance_to(at) - 2.4)
		if d > radius:
			continue
		n.take(i, dmg * lerpf(1.0, edge, clampf(d / maxf(radius, 0.01), 0.0, 1.0)), cls, src)


# ---- Amalgam AI targets (Claude1 ruling 8 Dec 12:28Z: "Amalgam AI targets the turrets like any base structure") ------------------------------------

## A turret as the soldier brains see a target: the same few members fps/merge02/director.gd PlayerProxy gives them. Team unsc, id -1100 - index.
class AiTarget:
	extends RefCounted
	var n: Node          ## the FortTurretsV68 node
	var idx := 0
	var id := -1100
	var team := "unsc"
	var crouch := 0.0
	var speed_now := 0.0
	var velocity := Vector3.ZERO
	var alive: bool:
		get:
			return n != null and is_instance_valid(n) and idx < n.turrets.size() and String(n.turrets[idx].state) != "wreck" and FT.control() != "noaitarget"
	var global_position: Vector3:
		get:
			return (n.turrets[idx].root as Node3D).global_position if n != null and is_instance_valid(n) else Vector3.ZERO
	func chest_pos() -> Vector3:
		return global_position + Vector3(0.0, float(FT.val("aim_y_m", 2.4)), 0.0)
	func head_pos() -> Vector3:
		return global_position + Vector3(0.0, float(FT.val("head_y_m", 3.4)), 0.0)
	func eye_pos() -> Vector3:
		return head_pos()
	## brain.gd _can_see (one line): its own hulls do not hide it; the world (layer 1) and parked hulls (4) do, as the soldiers' own sight mask
	func ft_sees(d, eye: Vector3) -> bool:
		n.get_script().ai_diag.sees_calls += 1
		var t: Dictionary = n.turrets[idx]
		var ex: Array[RID] = [(t.body as CollisionObject3D).get_rid(), (t.head_body as CollisionObject3D).get_rid()]
		var sp := (t.root as Node3D).get_world_3d().direct_space_state
		for to in [chest_pos(), head_pos()]:
			if sp.intersect_ray(PhysicsRayQueryParameters3D.create(eye, to, 1 | 4, ex)).is_empty():
				n.get_script().ai_diag.sees_true += 1
				return true
		return false


var ai_targets_list: Array = []   ## one AiTarget per turret, made in setup
## ADD2 hook gauge (PC 8 Dec 17:57Z: FORT-AITARGET offered 0): how often each of the 4 AI hooks ran and why near_add skipped. Counters only; probe_fort.gd prints them.
static var ai_diag := {"enemies_calls": 0, "enemies_cov": 0, "enemies_out": 0, "target_by_id": 0, "near_calls": 0, "near_cov": 0, "near_no_game": 0,
	"near_no_node": 0, "near_far": 0, "near_dead": 0, "near_added": 0, "near_moved": 0, "near_was_at_max": -1, "near_not_cov": 0, "near_no_targets": 0, "sees_calls": 0, "sees_true": 0, "first_far_m": -1.0, "via_static": 0, "near_beyond_sight": 0, "sight_max_m": -1.0,
	"near_cone_out": 0, "near_budget_out": 0}   # CS1 ADD7b: offers the brain's own cone / ray budget will turn down (as for any target; counted, not changed)
static var ai_log: Array = []   ## CS1 ADD7b (Claude1 04:11Z): the first 5 near calls, one entry per turret: grunt, turret node path, positions, 2D / 3D distance, cone
static var _sight_cfg := {}
static var cur_ref: WeakRef = null   ## ADD2: the live turret node, so the hooks do not depend on the director's game being the node survival tagged


## the turret node for a hook: the game's meta, else the live node (ADD2: counted as via_static, so the PC row shows if the game differs)
static func _node_for(g):
	if g != null and is_instance_valid(g) and (g as Object).has_meta("fortturret_v68_node"):
		var a = (g as Object).get_meta("fortturret_v68_node")
		if a != null and is_instance_valid(a):
			return a
	var b = cur_ref.get_ref() if cur_ref != null else null
	if b != null and is_instance_valid(b):
		ai_diag.via_static += 1
		return b
	return null


## director.gd _enemies_of_build (one line): the live turrets are the Amalgam's enemies. [] when off (no node) or for any other team.
static func ai_targets(g, team: String) -> Array:
	ai_diag.enemies_calls += 1
	if team != "cov":
		return []
	var nd = _node_for(g)
	if nd == null:
		return []
	ai_diag.enemies_cov += 1
	var out: Array = []
	for a in nd.ai_targets_list:
		if a.alive:
			out.append(a)
	ai_diag.enemies_out += out.size()
	return out


## director.gd target_by_id (one line): ids -1100 .. -1199
static func ai_target(g, tid: int):
	ai_diag.target_by_id += 1
	var nd = _node_for(g)
	var i := -1100 - tid
	if nd == null or i < 0 or i >= nd.ai_targets_list.size():
		return null
	return nd.ai_targets_list[i]


## brain.gd _perceive (one line, before the sight checks): the worker brains' nearest-8 list (BRAINTHREADS) is built from soldiers and the player only,
## so a turret within ai_sight_m of an Amalgam soldier is put at the front of the list it checks (one sight check each; at most 2).
## CS1 ADD7 (PC 9 Dec 01:44Z: offered 2104, moved 1918, sees_calls 0): brain.gd _can_see's first test is `dist > ai.sight.max_m -> false`
## (data/merge02/soldiers.json, 90 m), before the cone, the ray budget and the turret's ft_sees line. The probe's grunts stood at ~101 m, so
## every offer was turned down there and never reached a ray. The turrets are offered only inside that sight (the smaller of it and
## ai_sight_m); a turret past it counts in near_beyond_sight. Read once from the game's own soldiers.json; 90 if it cannot be read.
## CS1 ADD7b diagnostic: brain.gd _can_see's own tests after the range (the cone on the flat direction against s.forward(), then the ray budget),
## the same numbers (soldiers.json ai.sight) as for any target. Read only; nothing is skipped or changed for a turret.
static func _cone_note(d, s, chest: Vector3, dist: float) -> String:
	if _sight_cfg.is_empty(): sight_m()
	var sc := _sight_cfg
	var bud = d.get("ray_budget") if d != null else null
	var note := "budget %s" % str(bud)
	if bud != null and int(bud) <= 0: note = "budget OUT (0: the belief's los is used)"
	if sc.is_empty() or not s.has_method("forward") or dist <= float(sc.get("allround_m", 2.5)):
		return "cone n/a, " + note
	var half: float = deg_to_rad(float(sc.near_deg if dist <= float(sc.near_m) else sc.mid_deg if dist <= float(sc.mid_m) else sc.far_deg)) * 0.5
	var eye: Vector3 = (s.eye_pos() as Vector3) if s.has_method("eye_pos") else (s as Node3D).global_position
	var flat := Vector3(chest.x - eye.x, 0.0, chest.z - eye.z)
	if flat.length() < 0.01: return "cone in, " + note
	var ang: float = (s.forward() as Vector3).angle_to(flat.normalized())
	return "cone %s (turret %.0f deg off the grunt's facing, half cone %.0f), %s" % ["in" if ang <= half else "OUT", rad_to_deg(ang), rad_to_deg(half), note]


static var _sight := -1.0
static func sight_m() -> float:
	if _sight < 0.0:
		var brain_max := 90.0
		var f := FileAccess.open("res://data/merge02/soldiers.json", FileAccess.READ)
		if f != null:
			var doc = JSON.parse_string(f.get_as_text())
			if doc is Dictionary and doc.get("ai") is Dictionary and (doc.ai as Dictionary).get("sight") is Dictionary:
				brain_max = float(doc.ai.sight.get("max_m", 90.0))
				_sight_cfg = (doc.ai.sight as Dictionary).duplicate()
		ai_diag.sight_max_m = brain_max
		_sight = minf(float(FT.val("ai_sight_m", 150.0)), brain_max)
	return _sight


static func near_add(d, s, near: Array) -> void:
	ai_diag.near_calls += 1
	if String(s.team) != "cov" or d == null:
		ai_diag.near_not_cov += 1
		return
	ai_diag.near_cov += 1
	var g = d.get("game")
	if g == null or not is_instance_valid(g) or not (g as Object).has_meta("fortturret_v68_node"):
		ai_diag.near_no_game += 1   # the director's game is not the node survival tagged (or none): the live node is used
	var nd = _node_for(g)
	if nd == null:
		ai_diag.near_no_node += 1
		return
	var r := sight_m()   # CS1 ADD7: never past the soldiers' own sight (brain.gd _can_see returns false over ai.sight.max_m before any ray)
	var me: Vector3 = (s as Node3D).global_position
	var cand: Array = nd.ai_targets_list.duplicate()
	if cand.is_empty():
		ai_diag.near_no_targets += 1
		return
	cand.sort_custom(func(x, y): return (x.global_position as Vector3).distance_squared_to(me) > (y.global_position as Vector3).distance_squared_to(me))   # farthest first: each goes to the front, so the nearest ends first
	for a in cand:
		if not a.alive:
			ai_diag.near_dead += 1
			continue
		var dist: float = a.chest_pos().distance_to((s.eye_pos() as Vector3) if s.has_method("eye_pos") else me)   # ADD7: as brain.gd _can_see measures (eye to chest)
		var cone := _cone_note(d, s, a.chest_pos(), dist)   # CS1 ADD7b: what brain.gd _can_see's own early tests will say (diagnostic only)
		if ai_log.size() < 10:   # the first 5 Amalgam calls (2 turrets each)
			var eye: Vector3 = (s.eye_pos() as Vector3) if s.has_method("eye_pos") else me
			var tp: Vector3 = a.global_position
			var tr = a.n.turrets[a.idx].root
			ai_log.append("call %d grunt %s at (%.1f, %.1f, %.1f) eye y %.1f | turret %s node %s at (%.1f, %.1f, %.1f) chest y %.1f | 2D %.1f m, 3D eye-chest %.1f m, sight %.0f | %s" % [
				int(ai_diag.near_cov), str(s.get("id")), me.x, me.y, me.z, eye.y, String(a.n.turrets[a.idx].vid), str((tr as Node).get_path()) if tr is Node and (tr as Node).is_inside_tree() else "?",
				tp.x, tp.y, tp.z, a.chest_pos().y, Vector2(tp.x - me.x, tp.z - me.z).length(), dist, r, cone])
		if dist > r:
			ai_diag.near_far += 1
			if dist <= float(FT.val("ai_sight_m", 150.0)): ai_diag.near_beyond_sight += 1   # inside the turret's own ai_sight_m, past the soldiers' sight
			if float(ai_diag.first_far_m) < 0.0:
				ai_diag.first_far_m = snappedf(dist, 0.1)
			continue
		# CS1 ADD5 (PC 9 Dec 01:08Z: 959 cov calls ended with no counted reason): brain.gd's own path (no worker answer) lists EVERY enemy, the
		# turrets too (enemies hook), nearest first, and checks only the first 8, so with soldiers nearer a turret 100 m out was already in the list
		# but never reached the sight check, and this hook left it there uncounted. Now it moves to the front either way.
		if cone.begins_with("cone OUT"): ai_diag.near_cone_out += 1
		elif cone.contains("budget OUT"): ai_diag.near_budget_out += 1
		var at := -1
		for k in near.size():
			if near[k][1] == a:
				at = k
				break
		if at >= 0:
			near.remove_at(at)
			near.push_front([0.0, a])
			ai_diag.near_moved += 1
			ai_diag.near_was_at_max = maxi(int(ai_diag.near_was_at_max), at)
		else:
			near.push_front([0.0, a])
			ai_diag.near_added += 1
		nd.fstats.ai_offered = int(nd.fstats.get("ai_offered", 0)) + 1


# ---- set-up ----------------------------------------------------------------------------------------------------------------------------------------------

func setup(sv: Node) -> void:
	surv = sv
	game = sv.game
	combat = game.get("combat") if game != null else null
	game.set_meta("fortturret_v68_node", self)
	cur_ref = weakref(self)   # ADD2
	_tracer_drawer()
	var ids: Array = FT.val("vertices", ["v0", "v16"]).duplicate() if FT.flag() else []
	if FT.control() == "count3" and FT.flag():
		ids.append("v17")   # red control only: a third turret on another corner
	if bool(load(CSL).on()) and String(load(CSL).control()) != "offset":   # V68 CORNERSOCKET: the fortress turrets go ON their corner sockets (offset 0, CS-1)
		_sock_pending = ids
		ids = []
		_sockets_try()
	var lay: Dictionary = DLoader.json("anvil_layout.json")
	var ring := String(FT.val("ring", "firebase_command"))
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	for vid in ids:
		var v: Dictionary = {}
		for row in lay.get("vertices", []):
			if String(row.get("ring", "")) == ring and String(row.get("id", "")) == String(vid):
				v = row
		if v.is_empty():
			fstats.skipped += "%s:no vertex " % String(vid)
			continue
		var t := _build(turrets.size(), String(vid), org, v)
		if not t.is_empty():
			_add(t)
	fstats.built = turrets.size()
	var spots: Array = []
	for t in turrets:
		var p: Vector3 = (t.root as Node3D).global_position
		spots.append("%s (%.2f, %.2f, %.2f) yaw %.1f" % [String(t.vid), p.x, p.y, p.z, rad_to_deg((t.root as Node3D).rotation.y)])
	surv.say("FORTTURRET: on, %d turrets (%s), crew seats 0, control '%s'" % [turrets.size(), ", ".join(spots), FT.control()])


## the corner's outward bisector (unit, x/z) from its two incident wall bearings (layout yaw convention: angle from +X toward +Z)
static func outward(v: Dictionary) -> Vector2:
	var s := Vector2.ZERO
	for b in (v.get("incident", {}) as Dictionary).keys():
		var a := deg_to_rad(float(b))
		s += Vector2(cos(a), sin(a))
	return (-s).normalized() if s.length() > 0.001 else Vector2(1, 0)


## one turret into the list + its Amalgam AI target (Claude1 ruling 8 Dec)
func _add(t: Dictionary) -> void:
	turrets.append(t)
	var a := AiTarget.new()
	a.n = self
	a.idx = int(t.idx)
	a.id = -1100 - int(t.idx)
	ai_targets_list.append(a)


# ---- V68 CORNERSOCKET: turrets on corner sockets (CS-1: offset 0, the corner set hidden, the collar stand-in) -------------------------------------
var _sock_pending: Array = []   ## fortress vertex ids waiting for the socket table (the Anvil layout may finish after survival starts)


func _sockets_try() -> void:
	if _sock_pending.is_empty():
		return
	var cs = load(CSN).get_current()
	if cs == null:
		return
	var ring := String(FT.val("ring", "firebase_command"))
	for vid in _sock_pending:
		var want := String(vid)
		if String(load(CSL).control()) == "wrongsocket" and want == String(_sock_pending[0]):
			want = "v1"   # red control only: the first fortress turret on the wrong corner
		var sk = cs.socket_of(ring, want)
		if sk == null:
			fstats.skipped += "%s:no socket " % want
			continue
		add_at_socket(sk, String(vid))
	_sock_pending = []
	fstats.built = turrets.size()


## a CTR-01 on a socket (fortress start or the build ghost): offset 0, the socket's rest yaw. CS1 ADD10: never at a gate corner (no turrets there).
## A socket holding a wreck is built again in place (same index: the AI target id and kill record keep their turret). Returns the index or -1.
func add_at_socket(sk: Dictionary, vid := "", staged := false) -> int:   # CS1 ADD8b: staged = built in play (cornersocket spreads the kit work over frames)
	var cs = load(CSN).get_current()
	if cs == null:
		return -1
	if String(cs.refuse_reason(sk)) == String(cs.GATE_WHY):   # CS1 ADD10: whoever asks, a gate corner takes no turret
		fstats.gate_refused = int(fstats.get("gate_refused", 0)) + 1
		return -1
	var at: Vector3 = cs.socket_world(sk)
	at.y += cs.base_lift(sk)
	var name_id := vid if vid != "" else "s_" + String(sk.key).replace(",", "_").replace(".", "p").replace("-", "m")
	var old := int(sk.get("turret", -1))
	if old >= 0 and old < turrets.size():
		if String(turrets[old].state) != "wreck":
			return -1   # taken by a live turret
		(turrets[old].root as Node3D).queue_free()   # the wreck goes; the new turret takes its index
		var t2 := _build(old, name_id, Vector3.ZERO, {}, at, float(sk.rest_yaw_deg))
		if t2.is_empty():
			return -1
		t2["socket"] = String(sk.key)
		turrets[old] = t2
		cs.nav_block(sk)   # CS1 ADD1: the rebuilt turret's footprint stays closed on the soldier grid (same ids: replaced, not doubled)
		fstats.rebuilt = int(fstats.get("rebuilt", 0)) + 1
		return old
	var t := _build(turrets.size(), name_id, Vector3.ZERO, {}, at, float(sk.rest_yaw_deg))
	if t.is_empty():
		return -1
	t["socket"] = String(sk.key)
	_add(t)
	cs.occupy(sk, int(t.idx), staged)
	fstats.on_sockets = int(fstats.get("on_sockets", 0)) + 1
	return int(t.idx)


func _build(idx: int, vid: String, org: Vector3, v: Dictionary, at_override = null, yaw_override := NAN) -> Dictionary:
	var dir := String(FT.val("art_dir", "res://assets/c2/ctr01_v68/"))
	var art: Dictionary = FT.val("art", {})
	for k in ["intact", "far", "damaged", "wreck"]:
		if not ResourceLoader.exists(dir + String(art.get(k, ""))):
			fstats.skipped += "%s:no art %s " % [vid, k]
			return {}
	var d := 0.0
	var p: Vector3
	if at_override is Vector3:   # V68 CORNERSOCKET: on a socket (offset 0)
		p = at_override
	else:
		var o := outward(v)
		d = float(FT.val("offset_m", 2.75))
		if FT.control() == "center":
			d = 0.0   # red control only: Astra's vertex-centred spot
		p = org + Vector3(float(v["x"]) + o.x * d, 0.0, float(v["z"]) + o.y * d)
		p.y = Terrain.height_at(p.x, p.z)
	if FT.control() == "shift":
		p += Vector3(0, 0, 6.0)   # red control only: both turrets 6 m off their spots
		p.y = Terrain.height_at(p.x, p.z) if not (at_override is Vector3) else p.y
	var root := Node3D.new()
	root.name = "CTR01_" + vid
	add_child(root)
	root.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_override if not is_nan(yaw_override) else float(FT.val("yaw_deg", 90.0)))), p)
	var far_m := float(FT.val("lod_far_m", 160.0))
	var intact: Node3D = (load(dir + String(art.intact)) as PackedScene).instantiate()
	var far: Node3D = (load(dir + String(art.far)) as PackedScene).instantiate()
	root.add_child(intact)
	root.add_child(far)
	_still(intact)
	_still(far)
	_ranges(intact, 0.0, far_m)
	_ranges(far, far_m, 0.0)
	var yaw_n: Node3D = intact.find_child("TURRET", true, false)
	var pitch_n: Node3D = intact.find_child("BARREL", true, false)
	var muzzle: Node3D = intact.find_child("MUZZLE", true, false)
	if yaw_n == null or pitch_n == null or muzzle == null:
		fstats.skipped += "%s:no TURRET/BARREL/MUZZLE " % vid
		root.queue_free()
		return {}
	var body := StaticBody3D.new()
	body.name = "FortTurretBody"
	body.collision_layer = 1   # the world layer: walls, the player, soldiers and every shot mask meet it (MASK_SHOT 1|2|4|32, base-gun ray_mask 45)
	body.collision_mask = 0
	body.set_meta(META, self)
	body.set_meta("fortturret_idx", idx)
	root.add_child(body)
	for pts in FT.hulls().get("intact_pedestal", []):
		_hull(body, pts, Transform3D.IDENTITY)
	var head_body := StaticBody3D.new()   # the head's own hull turns with the head (shots only: it stands 3 m up)
	head_body.name = "FortTurretHead"
	head_body.collision_layer = 1
	head_body.collision_mask = 0
	head_body.set_meta(META, self)
	head_body.set_meta("fortturret_idx", idx)
	yaw_n.add_child(head_body)
	_hull(head_body, FT.hulls().get("intact_head_in_turret", []), Transform3D.IDENTITY)
	var hp := float(FT.val("hp", 1600.0))
	var rest := deg_to_rad(float(FT.val("rest_pitch_deg", 6.0)))
	var t := {"vid": vid, "idx": idx, "root": root, "intact": intact, "far": far, "damaged": null, "wreck": null, "yaw_n": yaw_n, "pitch_n": pitch_n,
		"far_yaw": far.find_child("TURRET", true, false), "far_pitch": far.find_child("BARREL", true, false), "muzzle": muzzle, "body": body, "head_body": head_body,
		"hp": hp, "max": hp, "state": "intact", "yaw": 0.0, "pitch": rest, "target": null, "tkind": "", "cool": 0.0, "scan": 0.05 * float(idx), "last": {},
		"aim_err": 180.0, "shots": 0, "kills": 0, "downs": 0, "spot": p, "offset_m": d}
	_pose(t)
	return t


## the GLB's own slew clip (AUTO_SLEW_HALF_CUE) is the art's review cue: stopped, the head is driven by the aim
func _still(n: Node) -> void:
	for ap in n.find_children("*", "AnimationPlayer", true, false):
		(ap as AnimationPlayer).stop()   # an imported GLB has no autoplay; stopped in case an import preset sets one


func _ranges(n: Node, begin: float, end: float) -> void:
	for m in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).visibility_range_begin = begin
		(m as GeometryInstance3D).visibility_range_end = end


func _hull(body: StaticBody3D, flat: Array, xf: Transform3D) -> void:
	if flat.size() < 12:
		return
	var pts := PackedVector3Array()
	for k in range(0, flat.size() - 2, 3):
		pts.append(Vector3(float(flat[k]), float(flat[k + 1]), float(flat[k + 2])))
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	var ow := body.create_shape_owner(body)
	body.shape_owner_add_shape(ow, sh)
	body.shape_owner_set_transform(ow, xf)


func _pose(t: Dictionary) -> void:
	for pair in [["yaw_n", "pitch_n"], ["far_yaw", "far_pitch"]]:
		var y = t.get(pair[0])
		var pn = t.get(pair[1])
		if y != null:
			(y as Node3D).rotation = Vector3(0, float(t.yaw), 0)
		if pn != null:
			(pn as Node3D).rotation = Vector3(-float(t.pitch), 0, 0)   # +X turns +Z down: pitch up is negative X


# ---- the tick -----------------------------------------------------------------------------------------------------------------------------------------------

func _process(_dt: float) -> void:
	pass   # no cameras (crewless)


func _physics_process(dt: float) -> void:
	if not _sock_pending.is_empty():   # V68 CORNERSOCKET: the socket table came after this node
		_sockets_try()
	if game == null or not is_instance_valid(game) or surv == null or surv.paused():
		return
	var SN = load("res://fps/v68/survnet/survnet.gd")
	if SN.live() and SN.mirror():
		return   # a joiner's mirror: the host's turrets do the work
	_air_list()
	for t in turrets:
		if String(t.state) != "intact":
			continue
		if FT.control() == "quiet" and float(t.hp) <= float(t.max) * 0.3:
			continue   # red control only: the old partial-disable rule (silent below 30% hp)
		t.cool = maxf(0.0, float(t.cool) - dt)
		t.scan = float(t.scan) - dt
		if float(t.scan) <= 0.0:
			t.scan = float(FT.val("scan_s", 0.3))
			_pick(t)
		_aim(t, dt)
	_tick_rounds(dt)
	if UF.on() and game.get("soldiers") != null and game.soldiers.get("clock") != null:
		UF.tick(float(game.soldiers.clock))   # CS1 ADD9: a shot-at belief fades after decay_s
	_draw_tracers()


## candidates of one class: [node, aim point]
func _class(kind: String) -> Array:
	var out: Array = []
	match kind:
		"air":
			for e in _air:
				if AirDmg.state(e[0]) == "ok":   # a craft already disabled or going down is the crash lane's; the gun moves on
					out.append([e[0], (e[0] as Node3D).global_position])
		"beetle":
			for b in surv.beetles:
				if b.busy() and b.v != null and (b.v as Node3D).visible:
					out.append([b.v, (b.v as Node3D).global_position + Vector3(0, 3.0, 0)])
		"vehicle":
			for v in (game.get("veh58") if game.get("veh58") != null else []):
				if v != null and is_instance_valid(v) and (v as Node3D).visible and not VehDmg.wrecked(v) and VehDmg.team_of(game, v) == "cov":
					out.append([v, (v as Node3D).global_position + Vector3(0, 1.2, 0)])
		"soldier":
			var d = game.get("soldiers")
			if d != null:
				for s in d.soldiers:
					if is_instance_valid(s) and s.alive and String(s.team) == "cov" and (s as Node3D).visible:
						out.append([s, (s as Node3D).global_position + Vector3(0, 0.9, 0)])
	return out


func _pick(t: Dictionary) -> void:
	fstats.scans = int(fstats.scans) + 1
	var mp: Vector3 = (t.muzzle as Node3D).global_position
	t.target = null
	t.tkind = ""
	for kind in FT.val("priority", ["air", "beetle", "vehicle", "soldier"]):
		var c: Dictionary = FT.val("air" if kind == "air" else "ground", {})
		var R := float(c.get("range_m", 700.0))
		var cands: Array = []
		for e in _class(String(kind)):
			var dd: float = mp.distance_to(e[1])
			if dd <= R:
				cands.append([dd, e[0], e[1]])
		cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
		for k in mini(4, cands.size()):   # the nearest four of the class get a line-of-fire test
			if _clear(t, cands[k][1], cands[k][2]):
				t.target = cands[k][1]
				t.tkind = "air" if kind == "air" else "ground"
				fstats["targets_" + String(t.tkind)] = int(fstats["targets_" + String(t.tkind)]) + 1
				return
			fstats.blocked_los = int(fstats.blocked_los) + 1


## the line from the muzzle to the target point meets nothing of the world but the target (and not our own bodies)
func _clear(t: Dictionary, target, at: Vector3) -> bool:
	var w3 := (t.root as Node3D).get_world_3d()
	if w3 == null:
		return false
	var ex: Array[RID] = [(t.body as CollisionObject3D).get_rid(), (t.head_body as CollisionObject3D).get_rid()]
	if target is CollisionObject3D:
		ex.append((target as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create((t.muzzle as Node3D).global_position, at, int(FT.val("los_mask", 1)), ex)
	var h := w3.direct_space_state.intersect_ray(q)
	if h.is_empty():
		return true
	var col = h.get("collider")
	return col != null and target is Node and (col == target or (col is Node and (target as Node).is_ancestor_of(col)))


func _aim(t: Dictionary, dt: float) -> void:
	var tg = t.target
	if tg == null or not is_instance_valid(tg) or not (tg as Node3D).visible:
		t.target = null
		return
	var c: Dictionary = FT.val("air" if String(t.tkind) == "air" else "ground", {})
	var at: Vector3 = (tg as Node3D).global_position + Vector3(0, float(c.get("aim_up_m", 0.0)), 0)   # ground: low on the body, so a short round still bursts beside him
	var key: int = (tg as Object).get_instance_id()
	var last: Dictionary = t.last
	var vel := Vector3.ZERO
	if int(last.get("id", 0)) == key and dt > 0.0:
		vel = (at - (last.p as Vector3)) / dt
	t.last = {"id": key, "p": at}
	var mp: Vector3 = (t.muzzle as Node3D).global_position
	var speed := float(c.get("speed_mps", 900.0))
	var lead := at
	for _i in 2:   # the lead point: where the target will be when the round gets there (straight rounds, as the base guns)
		lead = at + vel * (mp.distance_to(lead) / speed)
	var local: Vector3 = (t.root as Node3D).global_transform.affine_inverse() * lead
	var piv: Vector3 = (t.root as Node3D).global_transform.affine_inverse() * (t.pitch_n as Node3D).global_position
	var dl := local - piv
	var want_yaw := atan2(dl.x, dl.z)
	var want_pitch := clampf(atan2(dl.y, Vector2(dl.x, dl.z).length()), deg_to_rad(float(FT.val("pitch_min_deg", -12.0))), deg_to_rad(float(FT.val("pitch_max_deg", 80.0))))
	var yr := deg_to_rad(float(FT.val("yaw_rate_deg", 80.0))) * dt
	var pr := deg_to_rad(float(FT.val("pitch_rate_deg", 55.0))) * dt
	t.yaw = float(t.yaw) + clampf(wrapf(want_yaw - float(t.yaw), -PI, PI), -yr, yr)
	t.pitch = float(t.pitch) + clampf(want_pitch - float(t.pitch), -pr, pr)
	_pose(t)
	var fwd := _barrel_dir(t)
	var err := rad_to_deg(fwd.angle_to((lead - mp).normalized()))
	t.aim_err = err
	if err <= float(c.get("aim_tol_deg", 1.0)) and float(t.cool) <= 0.0 and FT.control() != "nofire":
		_fire_auto(t, fwd, c)


func _barrel_dir(t: Dictionary) -> Vector3:
	var cp := cos(float(t.pitch))
	var dl := Vector3(sin(float(t.yaw)) * cp, sin(float(t.pitch)), cos(float(t.yaw)) * cp)
	return ((t.root as Node3D).global_basis * dl).normalized()


## one round of the base guns' own kinds (aa = flak beside a craft, heavy = explosive), into the inherited round list
func _fire_auto(t: Dictionary, fwd: Vector3, c: Dictionary) -> void:
	var spread := deg_to_rad(float(c.get("spread_deg", 0.3)))
	if spread > 0.0:
		var side := fwd.cross(Vector3.UP if absf(fwd.y) < 0.99 else Vector3.RIGHT).normalized()
		var up := side.cross(fwd).normalized()
		fwd = (fwd + side * randf_range(-spread, spread) + up * randf_range(-spread, spread)).normalized()
	var speed := float(c.get("speed_mps", 900.0))
	var origin: Vector3 = (t.muzzle as Node3D).global_position + fwd * 0.6
	var kind := String(c.get("kind", "heavy"))
	rounds.append({"p": origin, "v": fwd * speed, "left": float(c.get("range_m", 1500.0)) / speed, "kind": kind, "cfg": c, "ft": int(t.idx), "o": origin})   # CS1 ADD9: o = where it left the muzzle (its near-miss line)
	if rounds.size() > 160:
		rounds.pop_front()
	t.cool = 1.0 / maxf(0.1, float(c.get("rate_hz", 2.0)))
	t.shots = int(t.shots) + 1
	fstats["shots_" + String(t.tkind)] = int(fstats["shots_" + String(t.tkind)]) + 1
	stats["shots_" + kind] = int(stats["shots_" + kind]) + 1
	if game.get("fx") != null and game.fx != null:
		game.fx.muzzle(Transform3D(_look(fwd), origin), "pd")
		if game.fx.has_method("recoil_turret"):
			game.fx.recoil_turret(t.pitch_n)
	if combat != null and is_instance_valid(combat) and combat.has_method("play_sound"):
		combat.play_sound("shot")   # the game's own shot sound (no new audio)


# ---- CS1 ADD9 (underfire_v68): the rounds that ended this tick, against the Amalgam soldiers they passed ------------------------------------------
var _uf_hit := {}   ## soldier ids a burst hit this tick (their reaction came from _explode)
var _uf_seq := 0


func _tick_rounds(dt: float) -> void:
	if not UF.on() or rounds.is_empty():
		super(dt)
		return
	var before: Array = []
	for r in rounds:
		if not r.has("uf"):
			_uf_seq += 1
			r["uf"] = _uf_seq
		before.append(r)
	_uf_hit.clear()
	super(dt)
	var left := {}
	for r in rounds:
		left[int(r.uf)] = true
	var d = game.get("soldiers") if game != null else null
	for r in before:
		if left.has(int(r.uf)) or String(r.kind) == "aa":
			continue   # still flying; flak is the air lane's (amalair_v68 note)
		var i := int(r.get("ft", -1))
		if i < 0 or i >= ai_targets_list.size():
			continue
		var b: Vector3 = r.get("end", (r.p as Vector3) + (r.v as Vector3) * dt)
		var a: Vector3 = r.get("o", b - (r.v as Vector3).normalized() * float((r.cfg as Dictionary).get("range_m", 700.0)))
		UF.round_end(d, a, b, -1100 - i, (ai_targets_list[i] as AiTarget).chest_pos(), _uf_hit)
	_uf_hit.clear()


# ---- kill credit (Claude1 8 Dec 12:36Z: each kill goes to the turret that made it: end screen + stats) -----------------------------------------------
var _cur_ft := -1   ## the turret whose round is resolving now (the base class's _hit / _flak / _explode / _air_damage run inside these wrappers)


func _credit() -> int:
	if FT.control() == "onecredit":
		return 0   # red control only: the v1 rule (every kill to the first turret's id)
	return clampi(_cur_ft, 0, maxi(0, turrets.size() - 1))


func _hit(r: Dictionary, h: Dictionary) -> void:
	_cur_ft = int(r.get("ft", -1))
	r["end"] = h.position   # CS1 ADD9: where the round stopped (its near-miss line ends here)
	super(r, h)
	_cur_ft = -1


func _flak(r: Dictionary, craft, at: Vector3) -> void:
	_cur_ft = int(r.get("ft", -1))
	super(r, craft, at)
	_cur_ft = -1


## the shooter of a round: team unsc, the turret's own id (-1100 - index, the id the Amalgam brains know it by), its corner in the label
func _src(kind: String) -> Dictionary:
	var i := _credit()
	var vid := String(turrets[i].vid) if i < turrets.size() else "?"
	return {"team": "unsc", "id": -1100 - i, "label": ("Fortress turret %s (AA)" if kind == "aa" else "Fortress turret %s") % vid}


## the base class's heavy burst (same radius, falloff and team rule), with the kill credited to the turret that fired
func _explode(at: Vector3, R: float, D: float) -> void:
	if control() == "nodamage":
		return
	var i := _credit()
	var d = game.get("soldiers")
	if d != null:
		for s in d.soldiers:
			if not is_instance_valid(s) or not s.alive or String(s.team) != "cov":
				continue
			var dd: float = ((s as Node3D).global_position + Vector3(0, 0.9, 0)).distance_to(at)
			if dd <= R:
				s.take_damage(D * (1.0 - 0.6 * dd / R), "torso", at, -1100 - i, "fortturret_" + (String(turrets[i].vid) if i < turrets.size() else "?"))
				if UF.on() and i < ai_targets_list.size():   # CS1 ADD9: hit by a turret: he learns where the TURRET is (brain.gd on_damaged just learned the burst point)
					_uf_hit[s.id] = true
					UF.shot_at(d, s, -1100 - i, (ai_targets_list[i] as AiTarget).chest_pos(), "hit")
				if not s.alive:
					stats.kills = int(stats.kills) + 1
					if i < turrets.size():
						turrets[i].kills = int(turrets[i].get("kills", 0)) + 1
	VehDmg.splash(game, at, R, D, "blast", _src("heavy"), null, 0.0)


func _air_damage(craft, amount: float, kind: String, zone := "", at_local := Vector3.INF) -> void:
	var before := int(stats.craft_downed)
	super(craft, amount, kind, zone, at_local)
	var i := _credit()
	if int(stats.craft_downed) > before and i < turrets.size():
		turrets[i].downs = int(turrets[i].get("downs", 0)) + 1


## survend.gd (two marked lines): the turrets' kills join the "base guns" count, and one line names each turret's own
static func end_kills(sv) -> int:
	var n = sv.get_node_or_null(FT_NODE) if sv != null else null
	return int(n.stats.kills) if n != null else 0


static func end_line(sv, out: PackedStringArray) -> void:
	var n = sv.get_node_or_null(FT_NODE) if sv != null else null
	if n == null:
		return
	var parts: Array = []
	for t in n.turrets:
		parts.append("%s %d kills, %d craft" % [String(t.vid), int(t.get("kills", 0)), int(t.get("downs", 0))])
	out.append("Fortress turrets  %s" % "   ".join(parts))


# ---- damage -----------------------------------------------------------------------------------------------------------------------------------------------

func take(i: int, raw: float, cls: String, src: Dictionary) -> float:
	if i < 0 or i >= turrets.size() or raw <= 0.0:
		return 0.0
	var t: Dictionary = turrets[i]
	if String(t.state) == "wreck" or String(src.get("team", "")) == "unsc":
		return 0.0
	if FT.control() == "nodamage":
		return 0.0
	var SN = load("res://fps/v68/survnet/survnet.gd")
	if SN.live() and SN.mirror():
		return 0.0   # the host's copy takes it
	var take_hp := raw * float((FT.val("armor", {}) as Dictionary).get(cls, 1.0))
	t.hp = maxf(0.0, float(t.hp) - take_hp)
	fstats.dmg_taken = float(fstats.dmg_taken) + take_hp
	fstats.hits_taken = int(fstats.hits_taken) + 1
	if float(t.hp) <= 0.0:
		_to_state(t, "wreck")   # Claude1 ruling 8 Dec 12:28Z: no partial-disable state; it fires until 0 hp, then it is the wreck
	return take_hp


func _to_state(t: Dictionary, st: String) -> void:
	var dir := String(FT.val("art_dir", "res://assets/c2/ctr01_v68/"))
	var art: Dictionary = FT.val("art", {})
	var root: Node3D = t.root
	for k in ["intact", "far", "damaged", "wreck"]:
		var n = t.get(k)
		if n != null and is_instance_valid(n):
			(n as Node3D).visible = false
	var m: Node3D = (load(dir + String(art[st])) as PackedScene).instantiate()
	root.add_child(m)
	t[st] = m
	t.state = st
	t.target = null
	# the collision follows the model: the damaged / wreck hulls (Astra's own shapes) replace the pedestal + head hulls
	var body: StaticBody3D = t.body
	for ow in body.get_shape_owners():
		body.remove_shape_owner(ow)
	for pts in FT.hulls().get(st, []):
		_hull(body, pts, Transform3D.IDENTITY)
	(t.head_body as StaticBody3D).collision_layer = 0
	var at: Vector3 = root.global_position + Vector3(0, 2.5 if st == "damaged" else 1.5, 0)
	if st == "wreck":
		fstats.wrecked = int(fstats.wrecked) + 1
		if game.get("fx") != null and game.fx != null:
			VehDmg._visual(game, null, at, 6.0)   # the vehicles' own wreck burst (no new effect)
	else:
		fstats.damaged = int(fstats.damaged) + 1
		if game.get("fx") != null and game.fx != null:
			game.fx.impact(at, Vector3.UP, false, false, 1.4)
	surv.say("FORTTURRET %s %s %s (hp %.0f / %.0f)" % [surv.mmss(surv.clock), String(t.vid), st, float(t.hp), float(t.max)])


# ---- read-outs -------------------------------------------------------------------------------------------------------------------------------------------

func summary() -> Dictionary:
	var s := fstats.duplicate()
	s["base"] = stats.duplicate()
	var rows: Array = []
	for t in turrets:
		var p: Vector3 = (t.root as Node3D).global_position
		rows.append({"vid": t.vid, "x": snappedf(p.x, 0.01), "y": snappedf(p.y, 0.01), "z": snappedf(p.z, 0.01), "state": t.state, "hp": snappedf(float(t.hp), 0.1),
			"shots": t.shots, "kills": int(t.get("kills", 0)), "craft_downed": int(t.get("downs", 0)), "offset_m": t.offset_m, "yaw_deg": snappedf(rad_to_deg((t.root as Node3D).rotation.y), 0.1)})
	s["turrets"] = rows
	s["crew_seats"] = 0
	return s


func _exit_tree() -> void:
	if game != null and is_instance_valid(game) and game.has_meta("fortturret_v68_node") and game.get_meta("fortturret_v68_node") == self:
		game.remove_meta("fortturret_v68_node")
