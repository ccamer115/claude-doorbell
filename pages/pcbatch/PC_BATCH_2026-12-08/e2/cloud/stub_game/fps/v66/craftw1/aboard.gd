## V66 lane CRAFTW1 (S-2026-11-26): one node on each package craft. Everything here is fiction (a video game).
##  - Walk floor (walk-in craft, craftw1_walk_v66): the package's floor, wall, ceiling, ramp and seat slabs as one body on the walk-only layer (512), a child of the craft.
##    The outer shell is solid on purpose (simple hitboxes for shots and for everyone outside). A person whose body is inside the walk volume is "aboard": he and the craft
##    stop colliding with each other (a collision exception, one pair), so he stands on the walk floor instead. Step off the ramp and the shell stops him again.
##  - Ramp: a craft with a RAMP_OPEN clip keeps its ramp down while parked and shut in flight (Costa: "a rear hatch that is open when landed").
## Cost: one box test per walk slab per watched body per physics tick while that body is within reach of the craft; nothing otherwise.
extends Node

const L := preload("res://fps/v66/craftw1/loader.gd")
const HEAD_M := 2.1   # a body whose feet are up to this far above a slab's box is in the room over that slab
const DOWN_M := 0.2
var craft
var walk_body: StaticBody3D
var boxes: Array[AABB] = []
var reach := 0.0
var side_m := 3.0
var aboard: Dictionary = {}            # body instance id -> true
var anim: AnimationPlayer
var ramp_clip := ""
var ramp_open := false
var checks := 0                        # box tests run (the gauge reads it)
var term_local = null                  # the weapons terminal's standing point, craft metres (null = this craft has none, or the seats switch is off)
const TERM_REACH_M := 2.2              # how near the standing point E means the terminal (on the cabin floor: within 0.7 m of its height)
const UseList := preload("res://fps/v59/seatdoor/use_list.gd")
const VulSettle66 := preload("res://fps/v66/vulghost/vulsettle.gd")


func setup(c) -> void:
	craft = c
	var id := String(c.actor_id)
	if L.walkin(id):
		var col: Dictionary = L.collision(id)
		col = load("res://fps/v68/edgecaps/edgecaps.gd").walk_fix(id + "_v68", col)   # EDGECAPS_V68 e2 (edgecaps_v68: walk pieces replaced/added; off = unchanged)
		walk_body = StaticBody3D.new()
		walk_body.name = "WalkFloorV66"
		walk_body.collision_layer = L.WALK_LAYER
		walk_body.collision_mask = 0
		for pts in col.get("walk", []):
			var v := PackedVector3Array()
			var bb := AABB()
			var first := true
			for p in pts:
				var q := Vector3(float(p[0]), float(p[1]), float(p[2]))
				v.append(q)
				bb = AABB(q, Vector3.ZERO) if first else bb.expand(q)
				first = false
			var shape := ConvexPolygonShape3D.new()
			shape.points = v
			var cs := CollisionShape3D.new()
			cs.shape = shape
			walk_body.add_child(cs)
			boxes.append(bb.grow(0.0))
			reach = maxf(reach, maxf(bb.position.length(), bb.end.length()))
		c.add_child(walk_body)
		load("res://fps/v68/edgecaps/edgecaps.gd").walk_caps(walk_body, id + "_v68", col)   # EDGECAPS_V68 e2 (edgecaps_v68: cylinders on sharp walk edges; off = none)
		c.add_collision_exception_with(walk_body)   # the craft never bumps into its own floor
		side_m = float((L._read().get("values", {}) as Dictionary).get("aboard_side_m", 3.0))
		reach += 3.0 + side_m
	if c.model != null:
		for a in c.model.find_children("*", "AnimationPlayer", true, false):
			if (a as AnimationPlayer).has_animation("RAMP_OPEN"):
				anim = a
				ramp_clip = "RAMP_OPEN"
				break
	# The weapons terminal (craftw1_seats_v66): an entry in the one E list that opens the game's own points shop. Prio 15: nearer the list's top than a
	# seat (20), so E at the terminal is the terminal even though the pilot's seat is within its own 4.2 m reach.
	var tm = L.marker(id, "TERMINAL_REQUISITION")
	if tm != null and L.flag("craftw1_seats_v66"):
		term_local = tm
		# keyed by this node, not by the craft id: a second game in the same process (the two-seat windows, a real window's own second world) has its own
		# Vulture, and a shared key let the last one built replace the others' entries (found 27 Nov: the terminal offered nothing in a windowed run)
		UseList.add(Callable(self, "use_entries"), "craftw1_term_%s_%d" % [id, get_instance_id()])
	load("res://fps/v66/vulghost/vulmodel.gd").apply(c)   # VULGHOST (vulfix_v66): the wall quad across the ramp top is not drawn
	load("res://fps/v66/vulghost/vulengines.gd").ensure(c)   # VULGHOST (vulengines_v66): the Vulture's own engines (nothing with the switch off or for another craft)
	set_physics_process(walk_body != null or anim != null)


## The world this craft is in can leave the tree and come back (the real app parks the body's world while the commander view is up): the entry is taken
## off the list on the way out, so it is put back on the way in (found 27 Nov: with a real window the terminal offered nothing).
func _enter_tree() -> void:
	if term_local != null and craft != null:
		UseList.add(Callable(self, "use_entries"), "craftw1_term_%s_%d" % [String(craft.actor_id), get_instance_id()])


func _exit_tree() -> void:
	if term_local != null and craft != null:
		UseList.remove("craftw1_term_%s_%d" % [String(craft.actor_id), get_instance_id()])


## The one E list asks every provider each tick: the terminal's entry when the player stands at it, on foot, in a parked craft.
func use_entries(game) -> Array:
	if term_local == null or craft == null or game != craft.get_parent() or String(craft.flight_state) != "parked":
		return []
	var pts = game.get("points_v58")
	var pl = game.get("player")
	if pts == null or pl == null or not pts.can_open() or bool(pts.shop_open):
		return []
	var pl_local: Vector3 = craft.to_local(pl.global_position)
	if pl_local.distance_to(term_local) > TERM_REACH_M or absf(pl_local.y - (term_local as Vector3).y) > 0.7:
		return []
	return [{"id": "craftw1_term_" + String(craft.actor_id), "prio": 15, "kind": "tap", "prompt": "E · Armory terminal · buy weapons and armour",
		"act": func() -> bool:
			pts.open_shop()
			return bool(pts.shop_open)}]


## The feet are in the walk volume: over (or just beside) one of the walk slabs. `side_m` is how far beside a slab still counts: the simple shell is a convex wrap, so it
## also fills open air (under a tail, round a ramp); a body that close to the walk floor is let through the shell and meets the walk walls instead (Costa: "physical things
## can block bullets, but not invisible barriers"). data 'values'.aboard_side_m, a GUESS.
func inside(feet_world: Vector3) -> bool:
	var p: Vector3 = craft.to_local(feet_world)
	for b in boxes:
		checks += 1
		if p.x >= b.position.x - side_m and p.x <= b.end.x + side_m and p.z >= b.position.z - side_m and p.z <= b.end.z + side_m and p.y >= b.position.y - DOWN_M and p.y <= b.end.y + HEAD_M:
			return true
	return false


func set_aboard(body: PhysicsBody3D, value: bool) -> void:
	var k := body.get_instance_id()
	if value == aboard.has(k):
		return
	if value:
		aboard[k] = true
		if not L.control_no_exception:
			body.add_collision_exception_with(craft)
			craft.add_collision_exception_with(body)
	else:
		aboard.erase(k)
		body.remove_collision_exception_with(craft)
		craft.remove_collision_exception_with(body)


## The bodies that can walk aboard: the player (and the second player of a split screen); a squad's Marines ride seats, they are not walked aboard yet (gap row).
func _walkers() -> Array:
	var out: Array = []
	var g = craft.get_parent()
	if g != null:
		for name in ["player", "player2"]:
			var p = g.get(name)
			if p is CharacterBody3D and is_instance_valid(p):
				out.append(p)
	for n in get_tree().get_nodes_in_group("craftw1_walker_v66"):
		if n is PhysicsBody3D and not out.has(n):
			out.append(n)
	return out


func _physics_process(_dt: float) -> void:
	if craft != null and L.hover(String(craft.actor_id)):
		VulSettle66.tick(craft, _dt)   # VULGHOST (vulfix_v66): an empty hover craft at rest rocks level onto its gear (nothing with the switch off)
	if walk_body != null:
		for body in _walkers():
			var b := body as PhysicsBody3D
			var near: bool = b.global_position.distance_to(craft.global_position) < reach
			var seated: bool = b.collision_layer == 0   # a seated player's body is switched off (infantry set_active(false))
			set_aboard(b, near and not seated and inside(b.global_position))
	if anim != null:
		var want: bool = String(craft.flight_state) == "parked"
		if want and L.hover(String(craft.actor_id)) and load("res://fps/v66/vulghost/loader.gd").flag("vulfix_v66"):   # VULGHOST (vulfix_v66, Costa 28 Nov: "the ramp doesn't come back up"): a hover craft never leaves 'parked' (only plane mode sets flight_state), so the ramp shuts on its gear contact instead: down when landed, up once it lifts off
			want = int(craft.support_count()) >= 2   # (gear rays, live: a parked craft that is not ticked still reads as landed)
		if want != ramp_open:
			ramp_open = want
			if want:
				anim.play(ramp_clip)
			else:
				anim.play_backwards(ramp_clip)
