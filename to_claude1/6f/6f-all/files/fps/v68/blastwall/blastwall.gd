extends RefCounted
## V68 BLASTWALL (Costa's Titan Beetle ruling 10 Dec 2026, carried to every blast): no splash damage through walls, and the player's shield takes a blast first.
##  1. A blast (Dragonfly bomb, crew shell / plasma mortar, plasma grenade, player grenade, vehicle or craft explosion, base heavy gun, tank / Warthog /
##     Vulture shell burst) only reaches a body (player, soldier) with nothing solid on layer 1 (Anvil walls, buildings, rock, ground, stopped wrecks)
##     between the blast point and that body's chest. A blocked body takes blocked_frac of it (0 = none; the old grenade rule let 25 % through for soldiers).
##     A vehicle or craft explosion also no longer throws a body that a wall shields.
##  2. Blast damage on the player goes through FeelBus.player_hit (the shield door every soldier round uses) before vitals.damage (before: health directly).
##  Untouched (rule 21, nothing immune): every vehicle and craft in the radius still takes the blast (VehDmg.splash / shell_hit), Firebase Command still
##  takes its bomb blast, props with hit() still take it. Walls and buildings have no hit points in V68, so nothing about them changes.
## Switch blastwall_v68 (env REACH_BLASTWALL_V68=on|off wins). OFF: on() false, every call hands back the V68 answer.
## Gauge controls (env REACH_BLASTWALL_CONTROL, never set in play): nolos (walls do not block), noshield (health directly).
## Fiction: a video game.

const PATH := "res://data/v68/blastwall.json"
const FeelBus := preload("res://fps/v64/feel/feel_bus.gd")

static var _on := -1
static var _doc: Dictionary = {}
static var _ctl := "?"
static var _from: Node3D = null
static var stats := {"rays": 0, "blocked": 0, "clear": 0, "shield_calls": 0, "shield_in": 0.0, "shield_out": 0.0, "by_reason": {}}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_BLASTWALL_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("blastwall_v68", false)) else 0
	return _on == 1


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_BLASTWALL_CONTROL").strip_edges().to_lower()
	return _ctl


static func reset() -> void:
	_on = -1
	_ctl = "?"


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func v(key: String, dflt):
	return (doc().get("values", {}) as Dictionary).get(key, dflt)


static func _world(node) -> World3D:
	if node is Node and (node as Node).is_inside_tree():
		var w := (node as Node).get_viewport().find_world_3d()
		if w != null:
			return w
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.find_world_3d() if tree != null else null


## true when nothing solid stands between the blast point and the body's chest. The ray starts lift_m above the blast point (a bomb on the sand does not
## count the sand) and step_m toward the body; a blast on a wall's face starts in or on that wall and meets its back face (wall chunks are solid both sides).
## OFF / nolos: always true.
static func clear(node, at: Vector3, chest: Vector3, exclude: Array = []) -> bool:
	if not on() or control() == "nolos" or not bool(v("splash_los", true)):
		return true
	var a := at + Vector3.UP * float(v("lift_m", 0.3))
	var to := chest - a
	if to.length() < 0.3:
		return true
	a += to.normalized() * float(v("step_m", 0.1))
	var w := _world(node)
	if w == null:
		return true
	var rids: Array[RID] = []
	for e in exclude:
		if e is CollisionObject3D and is_instance_valid(e):
			rids.append((e as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(a, chest, int(v("mask", 1)), rids)
	stats.rays = int(stats.rays) + 1
	if w.direct_space_state.intersect_ray(q).is_empty():
		stats.clear = int(stats.clear) + 1
		return true
	stats.blocked = int(stats.blocked) + 1
	return false


## The share of a blast that reaches this chest: 1.0 clear, blocked_frac behind a wall. OFF: 1.0.
static func frac(node, at: Vector3, chest: Vector3, exclude: Array = []) -> float:
	return 1.0 if clear(node, at, chest, exclude) else float(v("blocked_frac", 0.0))


## The old grenade rule (soldiers behind cover took x0.25; its ray also counts parked hulls, layer 4): OFF keeps it. ON: a wall (layer 1) between ->
## blocked_frac; the old rule's cover (a parked hull) still gives its x0.25. So ON never deals more than V68 did.
static func old_frac(node, at: Vector3, chest: Vector3, los_clear: bool) -> float:
	var old := 1.0 if los_clear else 0.25
	if not on() or control() == "nolos":
		return old
	return minf(old, frac(node, at, chest))


## A soldier hitbox caught by a shell's sphere query: the struck one always takes it; the rest only with a clear line. OFF: true.
static func col_ok(node, col, at: Vector3, struck: bool) -> bool:
	if struck or not on() or not (col is Node3D):
		return true
	var c: Vector3 = (col as Node3D).global_position
	var s = (col as Object).get_meta("m02_soldier") if (col as Object).has_meta("m02_soldier") else null
	if s != null and is_instance_valid(s) and s.has_method("chest_pos"):
		c = s.chest_pos()
	return clear(node, at, c)


## Blast damage on the player: the shield first (FeelBus.player_hit hands back what is left; all of it when the feel director is not live), then
## vitals.damage. The damage arrow points at the blast. OFF / noshield: vitals.damage(amount) as V68. Returns vitals.damage's answer.
static func player(game, amount: float, reason: String, at: Vector3, plasma: bool = false) -> bool:
	if game == null or game.get("vitals") == null:
		return false
	var left := amount
	if on() and control() != "noshield" and bool(v("shield", true)) and amount > 0.0 and game.get("soldiers") != null:
		if _from == null or not is_instance_valid(_from):
			_from = Node3D.new()
			_from.name = "BlastwallFrom"
			if game is Node:
				(game as Node).add_child(_from)
		if _from.is_inside_tree():
			_from.global_position = at
		left = float(FeelBus.player_hit(game.soldiers, _from, amount, plasma))
		stats.shield_calls = int(stats.shield_calls) + 1
		stats.shield_in = float(stats.shield_in) + amount
		stats.shield_out = float(stats.shield_out) + left
		var br: Dictionary = stats.by_reason
		br[reason] = int(br.get(reason, 0)) + 1
	if left <= 0.0:
		return true
	return preload("res://fps/combat/damage.gd").player_hit(game, left, reason, "foot", "blast")   # Step 6f-2
