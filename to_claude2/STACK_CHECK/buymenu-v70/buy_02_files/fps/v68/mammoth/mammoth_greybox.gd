extends Node3D
class_name MammothGreybox
## Mammoth greybox (jobs MAMMOTH_GREYBOX, MAMMOTH_GB2, MAMMOTH_GB3): the locked Bastion with the flight pad, walkable, with collision that is the shapes drawn.
## Behind the switch mammoth_greybox_v68 (OFF). Nothing here uses runtime physics: every moving part is a kinematic body this script moves.
##   MammothGreybox.spawn(parent, where)  -> the Mammoth, or null with the switch off
##   lift_call("bay"|"gantry"|"deckA")    ramps_down(true|false)    turret_aim(degrees)
##   set_detail("walk"|"outer")           the full walk set (near) or the small outer set (far)
## GB2 (Costa 20:41Z 7 Dec): the squad stairs are fixed (no parts move), the bay doors fold in three plates (A on the sill, B, C),
## and the inside is lit: meta.lights, each lighting only the hull pieces of its own group (visual layer 1 << bit), so no piece meets more than 8.
## GB3 (Claude1 22:08Z 7 Dec): the hull picture is one piece per light group (6, was 42 zones), so pick_lights keeps at most light_cap_spot and
## light_cap_omni lights of each group on (6 + 6, inside the renderer's 8 + 8 a piece, 2 + 2 left for the game's own lights), and lights fade in and
## out over light_blend_s. A NavigationLink3D per side step (jump links, on the world's navigation map) and jump_arc() / arc_at(): the scripted
## arc an AI body plays over a jump link (no runtime physics), with the game's jump numbers.
## GB3b (Claude1 23:26Z 7 Dec): the game's squads get a floor map of the Mammoth (MammothFloor, fps/v68/mammoth/mammoth_floor.gd): decks,
## stairs, ramps and the jump onto each side step, laid over the desert's walk by a few marked lines (APPLY.md). Data key squad_floor.
## Frame: +X port, +Y up, +Z nose, metres, ground y = 0.

const FLAG := "mammoth_greybox_v68"
const ENV := "REACH_MAMMOTH_GREYBOX_V68"
const DATA := "res://data/v68/mammoth_greybox.json"
const DIR := "res://assets/v68/mammoth_greybox/"
const L_WALK := 4          # layer "Vehicles": bodies stand on it, shots and craft hit it
const L_STEP := 512        # the game's walk-only layer: stair ramps (bodies stand on them, shots pass between the treads)
const L_OUTER := 1024      # a tag for the small outer set (it is also on L_WALK while it is the live set), so a test can ask for it alone
const MFloor = preload("res://fps/v68/mammoth/mammoth_floor.gd")   # GB3b: the squads' floor map

var meta := {}
var cfg := {}
var bodies := {}           # name -> AnimatableBody3D
var value := {}            # name -> where the part is now (metres or radians)
var goal := {}             # name -> where it is going
var rate := {}             # name -> units a second
var lift_stop := "bay"     # the stop the car stands at, "" while it moves
var lift_goal := "bay"
var want_ramps_down := true
var lights: Array = []     # Light3D, inside the hull
var light_on := true
var links: Array = []      # NavigationLink3D (GB3): the jump links onto the side steps
var squad_floor = null     # MammothFloor (GB3b): the floor map the game's squads walk; null when off, missing or stale
var detail := "walk"
var watch: Array = []      # Node3D the detail follows (players); empty = stay as set
var counts := {"walk": 0, "outer": 0, "step": 0, "posts": 0}
var _walk: Array = []
var _outer: Array = []
var _t := 0.0

static func cfg_read() -> Dictionary:
	var f := FileAccess.open(DATA, FileAccess.READ)
	if f == null: return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

static func on() -> bool:
	var e := OS.get_environment(ENV).to_lower()
	if e in ["on", "1", "true"]: return true
	if e in ["off", "0", "false"]: return false
	return bool(cfg_read().get("flags", {}).get(FLAG, false))

static func spawn(parent: Node, where: Transform3D, dir: String = DIR) -> MammothGreybox:
	if not on(): return null
	var m := MammothGreybox.new()
	m.name = "MammothGreybox"
	if not m.build(dir):
		m.free()
		return null
	parent.add_child(m)
	m.global_transform = where
	return m

static func _glb(path: String) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(path, st) != OK: return null
	return doc.generate_scene(st)

static func _meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null: out.append(n)
	for c in n.get_children(): _meshes(c, out)

func build(dir: String) -> bool:
	cfg = cfg_read()
	var f := FileAccess.open(dir + "mammoth_greybox_meta.json", FileAccess.READ)
	if f == null: return false
	meta = JSON.parse_string(f.get_as_text())
	var names: Array = ["HULL"] + meta.bodies.keys()
	for nm in names:
		var b := AnimatableBody3D.new()
		b.name = nm
		b.sync_to_physics = false
		b.collision_layer = 0
		b.collision_mask = 0
		bodies[nm] = b
	add_child(bodies["HULL"])
	for nm in meta.bodies.keys():
		var par: String = meta.bodies[nm].parent
		bodies[par].add_child(bodies[nm])
		var first: String = meta.bodies[nm].poses.keys()[0]
		value[nm] = float(meta.bodies[nm].poses[first]); goal[nm] = value[nm]; rate[nm] = 1.0
	var by_len := names.duplicate()
	by_len.sort_custom(func(a, b): return a.length() > b.length())
	# the picture
	var vis := _glb(dir + "Mammoth_GB.glb")
	if vis == null: return false
	var L := []
	_meshes(vis, L)
	for mi in L:
		var nm: String = String(mi.name).trim_prefix("VIS_")
		var tgt: Node = bodies.get(nm, bodies["HULL"])
		var k := MeshInstance3D.new()
		k.name = "VIS_" + nm
		k.mesh = mi.mesh
		tgt.add_child(k)
		# a hull zone VIS_HULL__G<bit>_<n> is on layer 1 (sun, the game's own lights) and on its group's layer (the inside lights)
		var g := nm.find("__G")
		if g >= 0:
			var bit := int(nm.substr(g + 3).get_slice("_", 0))
			k.layers = 1 | (1 << bit)
			# the decks and towers are not drawn from far off (the bay, seen through its doors, always is)
			if bit != int(meta.get("light_groups", {}).get("bay", 1)): k.visibility_range_end = float(cfg.get("interior_draw_m", 70.0))
		# GB3: every lamp face is in one unshaded piece: it needs no light and casts no shadow
		if nm.ends_with("_LAMPS"): k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# (tried: no sun shadows from the inside faces, 35-60% fewer draws inside, but the sun then leaks through the decks: kept on)
	vis.free()
	_make_lights()
	_make_links()
	# collision: one convex shape per named piece, the same call the game's vehicle packages use
	for spec in [["Mammoth_GB_WALK.glb", "WALK_", _walk], ["Mammoth_GB_COLLISION.glb", "COLLISION_", _outer]]:
		var sc := _glb(dir + spec[0])
		if sc == null: return false
		L = []
		_meshes(sc, L)
		for mi in L:
			var nm: String = String(mi.name)
			if not nm.begins_with(spec[1]): continue
			var rest := nm.substr(String(spec[1]).length())
			var bn := "HULL"
			for c in by_len:
				if rest.begins_with(c + "_"):
					bn = c
					break
			var cs := CollisionShape3D.new()
			cs.name = nm
			cs.shape = (mi.mesh as Mesh).create_convex_shape(true, false)
			cs.transform = mi.transform
			var step := nm.ends_with("__stair")
			cs.set_meta("layer", L_OUTER if spec[1] == "COLLISION_" else (L_STEP if step else L_WALK))
			bodies[bn].add_child(cs)
			(spec[2] as Array).append(cs)
			if spec[1] == "WALK_":
				counts["walk"] += 1
				if step: counts["step"] += 1
				# GB3c: a round post on each end of a rail panel (data key rail_posts). A capsule scraping a panel's sharp end while standing on
				# the floor can lock in Godot's physics (every way blocked but straight back; probe_walk's C-deck landing). Round ends do not.
				if nm.ends_with("__rail") and bn == "HULL" and bool(cfg.get("rail_posts", true)) and OS.get_environment("REACH_MAMMOTH_RAIL_POSTS_CONTROL") != "off":
					for post in rail_posts((cs.shape as ConvexPolygonShape3D).points):
						var pc := CollisionShape3D.new()
						pc.name = nm + "_post%d" % counts["posts"]
						var cy := CylinderShape3D.new()
						cy.radius = post[1]
						cy.height = post[2]
						pc.shape = cy
						pc.transform = Transform3D(Basis.IDENTITY, mi.transform * (post[0] as Vector3))
						pc.set_meta("layer", L_WALK)
						bodies[bn].add_child(pc)
						(spec[2] as Array).append(pc)
						counts["posts"] += 1
			else: counts["outer"] += 1
		sc.free()
	# markers the game side can use
	for k in meta.lift.stops.keys(): _marker("LIFT_STOP_" + String(k), _v(meta.lift.stops[k]))
	_marker("PAD_CENTRE", _v(meta.pad.centre))
	lift_stop = "bay"; lift_goal = "bay"
	value["LIFT_CAR"] = float(meta.bodies["LIFT_CAR"].poses["bay"]); goal["LIFT_CAR"] = value["LIFT_CAR"]
	value["GATE_BAY"] = float(meta.bodies["GATE_BAY"].poses["open"]); goal["GATE_BAY"] = value["GATE_BAY"]
	set_detail("walk")
	_place()
	# GB3b: the game's squads walk the baked floor map (Mammoth_GB_FLOOR.bin), not Godot navigation
	if bool(cfg.get("squad_floor", true)): squad_floor = MFloor.attach(self, dir)
	return true

func _v(a) -> Vector3: return Vector3(float(a[0]), float(a[1]), float(a[2]))


## GB3c: a rail panel's ends as [centre, radius, height] of an upright cylinder that covers each end's two sharp edges (the panel's frame).
## The upright edges are the point pairs that share x and z; the two edges nearest each other (the panel's thickness apart) are one end.
static func rail_posts(pts: PackedVector3Array) -> Array:
	var cols := {}
	for q in pts:
		var k := Vector2i(roundi(q.x * 1000.0), roundi(q.z * 1000.0))
		var e: Array = cols.get(k, [q.y, q.y])
		cols[k] = [minf(e[0], q.y), maxf(e[1], q.y)]
	var edges := []
	for k in cols.keys():
		if float(cols[k][1]) - float(cols[k][0]) > 0.2: edges.append([Vector2(k.x, k.y) / 1000.0, float(cols[k][0]), float(cols[k][1])])
	if edges.size() != 4: return []
	var out := []
	var used := {}
	for i in 4:
		if used.has(i): continue
		var best := -1
		var bd := INF
		for j in 4:
			if j == i or used.has(j): continue
			var d: float = (edges[i][0] as Vector2).distance_to(edges[j][0])
			if d < bd:
				bd = d
				best = j
		if best < 0 or bd > 0.12: return []
		used[i] = true
		used[best] = true
		out.append([i, best, bd])
	if out.size() != 2: return []
	var posts := []
	for k in 2:
		var e1: Array = edges[out[k][0]]
		var e2: Array = edges[out[k][1]]
		var o1: Array = edges[out[1 - k][0]]
		var o2: Array = edges[out[1 - k][1]]
		var mid: Vector2 = ((e1[0] as Vector2) + (e2[0] as Vector2)) * 0.5
		var other: Vector2 = ((o1[0] as Vector2) + (o2[0] as Vector2)) * 0.5
		if mid.distance_to(other) < 0.2: return []
		var t: float = out[k][2]
		var c: Vector2 = mid + (other - mid).normalized() * t * 0.5
		var lo := minf(e1[1], e2[1])
		var hi := maxf(e1[2], e2[2])
		posts.append([Vector3(c.x, (lo + hi) * 0.5, c.y), t * 0.5 * sqrt(2.0) + 0.001, hi - lo])
	return posts

## which moving part (or HULL) a collision piece named WALK_<part>_<piece>... or COLLISION_<part>_... belongs to
func piece_body(nm: String) -> String:
	var rest := nm.trim_prefix("WALK_").trim_prefix("COLLISION_")
	var best := "HULL"
	for c in bodies.keys():
		if rest.begins_with(String(c) + "_") and (best == "HULL" or String(c).length() > best.length()): best = c
	return best

func _marker(nm: String, p: Vector3) -> void:
	var m := Marker3D.new()
	m.name = nm
	m.position = p
	bodies["HULL"].add_child(m)

func marker(nm: String) -> Vector3: return (bodies["HULL"].get_node(nm) as Node3D).global_position

## the full walk set (every deck, door, stair and rail) or the small outer set (31 pieces) for when nobody is near
func set_detail(d: String) -> void:
	detail = d
	for nm in bodies.keys():
		var b: AnimatableBody3D = bodies[nm]
		var lay := 0
		for c in b.get_children():
			if c is CollisionShape3D:
				var is_outer: bool = int(c.get_meta("layer")) == L_OUTER
				c.disabled = is_outer != (d == "outer")
				if not c.disabled: lay |= int(c.get_meta("layer")) | (L_WALK if is_outer else 0)      # the outer set stands on the Vehicles layer too: that is what vehicles, craft and bodies read
		b.collision_layer = lay

func part_xf(nm: String, v: float) -> Transform3D:
	var b: Dictionary = meta.bodies[nm]
	var ax := _v(b.axis).normalized()
	if b.kind == "slide": return Transform3D(Basis.IDENTITY, ax * v)
	var p := _v(b.pivot)
	var bs := Basis(ax, v)
	return Transform3D(bs, p - bs * p)

func pose(nm: String, p: String) -> float: return float(meta.bodies[nm].poses[p])

func _place() -> void:
	for nm in value.keys(): (bodies[nm] as Node3D).transform = part_xf(nm, value[nm])

## put every part at its goal now (for spawning in a pose)
func snap() -> void:
	for i in 10:
		_step(1000.0)

## the inside lights: no shadows, faded out with distance, and only the nearest light_budget of them on at a time
## (the Compatibility renderer draws at most 32 positional lights a frame and 8 on one mesh)
func _make_lights() -> void:
	var holder := Node3D.new()
	holder.name = "LIGHTS"
	bodies["HULL"].add_child(holder)
	var fade := float(cfg.get("light_fade_m", 30.0))
	var i := 0
	for L in meta.get("lights", []):
		var l: Light3D
		if L.kind == "spot":
			var sp := SpotLight3D.new()
			sp.spot_range = float(L.range)
			sp.spot_angle = float(L.angle)
			sp.rotation_degrees = Vector3(-90, 0, 0)      # a spot shines down its -Z: turned to shine straight down
			l = sp
		else:
			var om := OmniLight3D.new()
			om.omni_range = float(L.range)
			l = om
		l.name = "L%03d_%s" % [i, String(L.space).replace(" ", "_")]
		l.position = _v(L.pos)
		l.light_energy = float(L.energy)
		l.light_color = Color(float(L.color[0]), float(L.color[1]), float(L.color[2]))
		l.light_cull_mask = 1 << int(L.bit)
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = fade
		l.distance_fade_length = 6.0
		l.set_meta("reach", float(L.range))
		l.set_meta("bit", int(L.bit))
		l.set_meta("spot", L.kind == "spot")
		l.set_meta("e", float(L.energy))
		l.set_meta("want", false)
		l.visible = false
		l.light_energy = 0.0
		holder.add_child(l)
		lights.append(l)
		i += 1
	light_on = bool(cfg.get("interior_lights", true))

## keep on the light_budget lights nearest to the eye (by distance to the edge of each light's reach), with at most light_cap_spot spots and
## light_cap_omni omnis of any one group (GB3: a group is one hull piece, and the renderer lights a piece with 8 spots and 8 omnis at most).
## instant: set the lights at once (stills, probes); otherwise _process blends them in and out over light_blend_s.
func pick_lights(eye: Vector3, instant := false) -> int:
	var d := []
	for i in lights.size():
		var l: Light3D = lights[i]
		d.append([l.global_position.distance_to(eye) - float(l.get_meta("reach")), i])
	d.sort_custom(func(a, b): return a[0] < b[0])
	var n := int(cfg.get("light_budget", 24))
	var cap_s := int(cfg.get("light_cap_spot", 6))
	var cap_o := int(cfg.get("light_cap_omni", 6))
	var used := {}
	var lit := 0
	# GB3: lights still fading out count against the renderer's limits (8 spot + 8 omni a mesh, 32 a frame): a light that is off starts its
	# fade-in only when its group has room now; otherwise it waits for the next pick (every 6 frames). probe_gb3 measured 9 without this.
	var shown := {}
	var shown_all := 0
	if not instant:
		for l in lights:
			if l.visible:
				shown_all += 1
				var kk := "%d_%s" % [int(l.get_meta("bit")), "s" if l.get_meta("spot") else "o"]
				shown[kk] = int(shown.get(kk, 0)) + 1
	for k in d.size():
		var l: Light3D = lights[d[k][1]]
		var key := "%d_%s" % [int(l.get_meta("bit")), "s" if l.get_meta("spot") else "o"]
		var v: bool = light_on and lit < n and int(used.get(key, 0)) < (cap_s if l.get_meta("spot") else cap_o)
		if v and not instant and not l.visible and bool(cfg.get("light_fade_guard", true)):
			if int(shown.get(key, 0)) >= 8 or shown_all >= 32: v = false
			else:
				shown[key] = int(shown.get(key, 0)) + 1
				shown_all += 1
		l.set_meta("want", v)
		if v:
			lit += 1
			used[key] = int(used.get(key, 0)) + 1
		if instant:
			l.visible = v
			l.light_energy = float(l.get_meta("e")) if v else 0.0
		elif v: l.visible = true
	return lit

func _blend(dt: float) -> void:
	var secs := maxf(float(cfg.get("light_blend_s", 0.3)), 0.01)
	for l in lights:
		var e := float(l.get_meta("e"))
		if l.get_meta("want"):
			l.light_energy = minf(e, l.light_energy + e * dt / secs)
		elif l.visible:
			l.light_energy = maxf(0.0, l.light_energy - e * dt / secs)
			if l.light_energy <= 0.0: l.visible = false

func _process(dt: float) -> void:
	if lights.is_empty(): return
	if Engine.get_process_frames() % 6 == 0:
		var cam := get_viewport().get_camera_3d()
		if cam != null: pick_lights(cam.global_position)
	_blend(dt)

## GB3: a NavigationLink3D per jump link in meta.links (ground to each side step), both ways, on the world's navigation map. The game's AI
## that reaches one plays arc_at() from its start to its end (a scripted arc, as rule 4 asks) instead of walking.
func _make_links() -> void:
	if not bool(cfg.get("nav_jump_links", true)): return
	var i := 0
	for Lk in meta.get("links", []):
		if String(Lk.get("kind", "")) != "jump": continue
		var nl := NavigationLink3D.new()
		nl.name = "NAVLINK_JUMP_%d" % i
		nl.start_position = _v(Lk.a)
		nl.end_position = _v(Lk.b)
		nl.bidirectional = true
		nl.navigation_layers = 1
		nl.set_meta("kind", "jump")
		nl.set_meta("label", String(Lk.name))
		bodies["HULL"].add_child(nl)
		links.append(nl)
		i += 1

## the jump from a to b with take-off speed v_up and gravity g (the game's infantry: 7 and 18): {ok, t (s), apex_m above a, h_mps}
static func jump_arc(a: Vector3, b: Vector3, v_up := 7.0, g := 18.0) -> Dictionary:
	var dy := b.y - a.y
	var disc := v_up * v_up - 2.0 * g * dy
	if disc < 0.0: return {"ok": false, "t": 0.0, "apex_m": v_up * v_up / (2.0 * g), "h_mps": 0.0}
	var t := (v_up + sqrt(disc)) / g
	return {"ok": true, "t": t, "apex_m": v_up * v_up / (2.0 * g), "h_mps": Vector2(b.x - a.x, b.z - a.z).length() / t}

## where the body's feet are t seconds into that jump (straight line in plan, the game's gravity in height)
static func arc_at(a: Vector3, b: Vector3, t: float, v_up := 7.0, g := 18.0) -> Vector3:
	var j := jump_arc(a, b, v_up, g)
	var tt: float = clampf(t, 0.0, float(j.t)) if j.ok else t
	var f: float = tt / float(j.t) if j.ok and float(j.t) > 0.0 else 0.0
	var p := a.lerp(b, f)
	p.y = a.y + v_up * tt - 0.5 * g * tt * tt
	return p

const GATES := {"bay": "GATE_BAY", "gantry": "GATE_GANTRY", "deckA": "GATE_DECKA"}

## true when every part has finished what it was asked to do
func is_still() -> bool:
	for nm in value.keys():
		if absf(value[nm] - goal[nm]) > 1e-5: return false
	if lift_stop != lift_goal: return false
	for k in GATES.keys():
		if absf(value[GATES[k]] - pose(GATES[k], "open" if k == lift_stop else "shut")) > 1e-4: return false
	var want := "down" if want_ramps_down else "travel"
	for nm in FOLD:
		if not _at(nm, want): return false
	return true

func lift_call(stop: String) -> void:
	if meta.bodies["LIFT_CAR"].poses.has(stop): lift_goal = stop

const FOLD := ["RAMP_BOW", "RAMP_BOW_B", "RAMP_BOW_C", "RAMP_STERN", "RAMP_STERN_B", "RAMP_STERN_C"]

func _at(nm: String, p: String) -> bool: return absf(value[nm] - pose(nm, p)) < 1e-4

## bay doors: down = a ramp to the ground; up = closed for travel, the three plates folded into the mouth, flush with the hull face
func ramps_down(down: bool) -> void: want_ramps_down = down

func turret_aim(deg: float) -> void:
	goal["TURRET_MAIN"] = deg_to_rad(deg)
	rate["TURRET_MAIN"] = deg_to_rad(float(cfg.get("turret_dps", 20.0)))

func _physics_process(dt: float) -> void:
	_t += dt
	_step(dt)
	if not watch.is_empty() and Engine.get_physics_frames() % 30 == 0:
		var lim := float(cfg.get("walk_detail_m", 150.0))
		var near := false
		for w in watch:
			if is_instance_valid(w) and (w as Node3D).global_position.distance_to(global_position) < lim: near = true
		if near != (detail == "walk"): set_detail("walk" if near else "outer")

func _step(dt: float) -> void:
	# lift: gates shut, then the car moves, then the gate at the stop drops
	var gates := GATES
	if lift_goal != lift_stop:
		var shut := true
		for g in gates.values():
			goal[g] = pose(g, "shut"); rate[g] = 1.2
			if absf(value[g] - goal[g]) > 1e-4: shut = false
		if shut:
			lift_stop = ""
			goal["LIFT_CAR"] = pose("LIFT_CAR", lift_goal); rate["LIFT_CAR"] = float(cfg.get("lift_mps", 1.2))
			if absf(value["LIFT_CAR"] - goal["LIFT_CAR"]) < 1e-5: lift_stop = lift_goal
	else:
		for k in gates.keys():
			goal[gates[k]] = pose(gates[k], "open" if k == lift_stop else "shut"); rate[gates[k]] = 1.2
	# bay doors. Opening: A swings out to level with B and C folded on it, B unfolds over the top, C unfolds below, A tilts down to the sand.
	# Closing runs the other way. B and C only move while A is level, so nothing swings through the ground.
	var rs := float(cfg.get("ramp_secs", 12.0))
	for e in ["RAMP_BOW", "RAMP_STERN"]:
		var a: String = e
		var b: String = e + "_B"
		var c: String = e + "_C"
		rate[a] = absf(pose(a, "travel") - pose(a, "level")) / (0.33 * rs)
		rate[b] = PI / (0.39 * rs)
		rate[c] = PI / (0.22 * rs)
		goal[b] = value[b]
		goal[c] = value[c]
		var p := "down" if want_ramps_down else "travel"
		if _at(b, p) and _at(c, p):
			goal[a] = pose(a, p)
		else:
			goal[a] = pose(a, "level")
			if _at(a, "level"):
				var first: String = b if want_ramps_down else c
				var second: String = c if want_ramps_down else b
				goal[first] = pose(first, p)
				if _at(first, p): goal[second] = pose(second, p)
	for nm in value.keys():
		if value[nm] != goal[nm]: value[nm] = move_toward(value[nm], goal[nm], rate[nm] * dt)
	_place()

