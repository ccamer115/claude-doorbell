extends Node3D
## V69 HEXGRID (hexgrid_v69, default OFF; Costa 10 Dec 2026 00:58Z): Firebase Anvil's 36 m build hexes, drawn where they make sense.
##   MAP    map_setup(t3) / map_tick(t3): the 3D tactical map's terrain shader draws the hex lines; the script fades them in as the camera comes
##          closer than values.map_full_m and out past map_gone_m (the map opens at 3,200 m: no hexes until you zoom in). The shader also drops
##          hexes that are too small on screen (the far side of a tilted view). One uniform; no extra draw.
##   BUILD  attach(desert_game_node, game): one MeshInstance3D of thin ribbons laid on the ground round the player's hex, shown (0.25 s fade)
##          while the requisition menu is open (survival: R, the pad buys). The four reserved big-gun hexes are amber. One draw while shown, none hidden.
## The grid (anvil_layout.json "grid"): flat-top, edge 18 m, centre x = 27 q, z = 31.177 (r + q/2) from pois.firebase_anvil.
## Data data/v69/hexgrid.json (the one reader); env REACH_HEXGRID_V69=on|off wins. Red controls: REACH_HEXGRID_CONTROL=always|nomap|nobuild.
## OLDMODEL put-back: force_v66() / reset(). Every hook is a pass-through while OFF. Fiction: a video game.

const PATH := "res://data/v69/hexgrid.json"
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const SQ3 := 1.7320508
const GROUND_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;
uniform float alpha = 0.0;
uniform vec3 eye = vec3(0.0);
uniform float fade_near = 120.0;
uniform float fade_far = 180.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float f = 1.0 - smoothstep(fade_near, fade_far, distance(w.xz, eye.xz));
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * alpha * f;
}
"""

static var _d: Dictionary = {}
static var _flags: Dictionary = {}
static var _forced := -1
static var _grid_org = null
static var _reserved = null
static var stats := {"map_setup": 0, "map_ticks": 0, "map_a": 0.0, "ground_builds": 0, "ground_hexes": 0, "ground_shown": false}

var game: Node = null
var mi: MeshInstance3D = null
var mat: ShaderMaterial = null
var a := 0.0
var centre_hex := Vector2i(1 << 20, 0)


# ---- switch + data ----------------------------------------------------------------------------------------------------------------------------------------

static func data() -> Dictionary:
	if _d.is_empty():
		var t = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_d = t if t is Dictionary else {"flags": {}, "values": {}}
	return _d


static func flag(name: String) -> bool:
	if not _flags.has(name):
		var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_flags[name] = true
		elif env in ["off", "0", "false"]:
			_flags[name] = false
		else:
			_flags[name] = bool((data().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


static func on() -> bool:
	return _forced != 0 and flag("hexgrid_v69")


static func value(k: String, dflt = null):
	return (data().get("values", {}) as Dictionary).get(k, dflt)


static func control() -> String:
	return OS.get_environment("REACH_HEXGRID_CONTROL").strip_edges().to_lower()


static func force_v66() -> void:
	_forced = 0


static func reset() -> void:
	_forced = -1
	_flags = {}
	_d = {}
	_grid_org = null
	_reserved = null


# ---- the grid ---------------------------------------------------------------------------------------------------------------------------------------------

static func edge_m() -> float:
	return 18.0


static func origin() -> Vector2:   ## world XZ of hex (0,0): pois.firebase_anvil (+ the layout grid's origin_xz, 0,0 today)
	if _grid_org == null:
		var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
		var o := Vector2(float(fb["x"]), float(fb["z"]))
		var lay = _layout()
		var oxz = (lay.get("grid", {}) as Dictionary).get("origin_xz", [0.0, 0.0])
		_grid_org = o + Vector2(float(oxz[0]), float(oxz[1]))
	return _grid_org


static func _layout() -> Dictionary:
	var p := "res://data/v66/desert/anvil_layout.json"
	var t = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null
	return t if t is Dictionary else {}


static func reserved() -> Dictionary:   ## Vector2i axial -> true (the empty big-gun hexes)
	if _reserved == null:
		_reserved = {}
		for rh in _layout().get("reserved_hexes", []):
			var ax: Array = rh.get("axial", [])
			if ax.size() == 2:
				_reserved[Vector2i(int(ax[0]), int(ax[1]))] = true
	return _reserved


static func centre(h: Vector2i) -> Vector2:   ## world XZ of a hex's centre
	var R := edge_m()
	return origin() + Vector2(1.5 * R * h.x, SQ3 * R * (h.y + h.x * 0.5))


static func axial_of(x: float, z: float) -> Vector2i:   ## the hex a world point is in (cube rounding)
	var R := edge_m()
	var p := Vector2(x, z) - origin()
	var qf := p.x / (1.5 * R)
	var rf := p.y / (SQ3 * R) - qf * 0.5
	var sf := -qf - rf
	var q := roundf(qf)
	var r := roundf(rf)
	var s := roundf(sf)
	var dq := absf(q - qf)
	var dr := absf(r - rf)
	var ds := absf(s - sf)
	if dq > dr and dq > ds:
		q = -r - s
	elif dr > ds:
		r = -q - s
	return Vector2i(int(q), int(r))


static func hex_dist(a: Vector2i, b: Vector2i) -> int:
	var dq := a.x - b.x
	var dr := a.y - b.y
	return (absi(dq) + absi(dr) + absi(dq + dr)) / 2


static func corner(c: Vector2, k: int) -> Vector2:   ## flat-top: corner 0 on +X, then every 60 deg toward +Z
	var ang := deg_to_rad(60.0 * k)
	return c + Vector2(cos(ang), sin(ang)) * edge_m()


# ---- MAP (3D tactical map terrain) ------------------------------------------------------------------------------------------------------------------------

static func map_wanted() -> bool:
	return on() and bool(value("map_on", true)) and control() != "nomap"


static func map_alpha(cam_d: float) -> float:   ## 1 = full lines, 0 = none, by the map camera's distance in metres
	if not on():
		return 0.0
	if control() == "nomap":
		return 0.0
	if control() == "always":
		return 1.0
	var full := float(value("map_full_m", 1200.0))
	var gone := float(value("map_gone_m", 1800.0))
	return 1.0 - smoothstep(full, maxf(full + 1.0, gone), cam_d)


static func map_setup(t3) -> void:
	if not on() or t3 == null or t3.tmat == null:
		return
	t3.tmat.set_shader_parameter("hex_org", origin())
	t3.tmat.set_shader_parameter("hex_r", edge_m())
	t3.tmat.set_shader_parameter("hex_a", 0.0)
	stats.map_setup = int(stats.map_setup) + 1


static func map_tick(t3) -> void:
	if not on() or t3 == null or t3.tmat == null:
		return
	var al := map_alpha(float(t3.cam_c.d)) if bool(value("map_on", true)) else 0.0
	t3.tmat.set_shader_parameter("hex_a", al * float(value("map_strength", 0.55)))
	stats.map_ticks = int(stats.map_ticks) + 1
	stats.map_a = al


# ---- BUILD (ground ribbons while the requisition menu is open) -------------------------------------------------------------------------------------------

static func attach(host: Node, g: Node):
	if not on() or not bool(value("build_on", true)) or host == null:
		return null
	var n = load("res://fps/v69/hexgrid/hexgrid.gd").new()
	n.name = "HexGroundV69"
	host.add_child(n)
	n.setup(g)
	return n


func setup(g: Node) -> void:
	game = g
	top_level = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sh := Shader.new()
	sh.code = GROUND_SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("fade_near", float(value("build_fade_near_m", 120.0)))
	mat.set_shader_parameter("fade_far", float(value("build_fade_far_m", 180.0)))
	mi = MeshInstance3D.new()
	mi.name = "HexGroundMesh"
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = mat
	mi.visible = false
	add_child(mi)


func building() -> bool:   ## the player is choosing something to build/buy: the requisition menu is open
	if control() == "nobuild" or game == null or not is_instance_valid(game):
		return false
	if has_meta("force_build"):   # gauge hook only (unit arm without a requisition node)
		return bool(get_meta("force_build"))
	var req = game.get_node_or_null("ReqV58")
	return req != null and req.has_method("is_open") and bool(req.is_open())


func _player_xz():
	if game == null or not is_instance_valid(game):
		return null
	var p = game.get("player")
	if p is Node3D and is_instance_valid(p):
		return Vector2(p.global_position.x, p.global_position.z)
	return null


func _process(dt: float) -> void:
	var want := building()
	var fade := maxf(0.01, float(value("build_fade_s", 0.25)))
	a = move_toward(a, 1.0 if want else 0.0, dt / fade)
	stats.ground_shown = a > 0.0
	if a <= 0.0:
		if mi.visible:
			mi.visible = false
		return
	var pxz = _player_xz()
	if pxz == null:
		return
	var h := axial_of(pxz.x, pxz.y)
	if centre_hex.x == (1 << 20) or hex_dist(h, centre_hex) >= 2:
		rebuild(h)
	mi.visible = true
	mat.set_shader_parameter("alpha", a * float(value("build_alpha", 0.6)))
	mat.set_shader_parameter("eye", Vector3(pxz.x, 0.0, pxz.y))


func rebuild(ch: Vector2i) -> void:
	centre_hex = ch
	var n := int(value("build_rings", 6))
	var lw := float(value("build_line_m", 0.35))
	var lift := float(value("build_lift_m", 0.25))
	var seg := maxf(1.0, float(value("build_seg_m", 4.5)))
	var bc: Array = value("build_colour", [0.62, 0.93, 1.0])
	var rc: Array = value("reserved_colour", [1.0, 0.7, 0.28])
	var c_norm := Color(float(bc[0]), float(bc[1]), float(bc[2]), 1.0)
	var c_res := Color(float(rc[0]), float(rc[1]), float(rc[2]), 1.0)
	var res := reserved()
	var edges := {}   # rounded midpoint -> [a, b, reserved]
	var hexes := 0
	for dq in range(-n, n + 1):
		for dr in range(maxi(-n, -dq - n), mini(n, -dq + n) + 1):
			var hx := Vector2i(ch.x + dq, ch.y + dr)
			hexes += 1
			var c := centre(hx)
			var is_res := res.has(hx)
			for k in 6:
				var p0 := corner(c, k)
				var p1 := corner(c, k + 1)
				var mid := (p0 + p1) * 0.5
				var key := Vector2i(roundi(mid.x * 4.0), roundi(mid.y * 4.0))
				if edges.has(key):
					if is_res:
						edges[key][2] = true
					continue
				edges[key] = [p0, p1, is_res]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := int(ceil(edge_m() / seg))
	for e in edges.values():
		var p0: Vector2 = e[0]
		var p1: Vector2 = e[1]
		var w := lw * (2.0 if e[2] else 1.0)
		var colr: Color = c_res if e[2] else c_norm
		var dir := (p1 - p0).normalized()
		var side := Vector2(-dir.y, dir.x) * (w * 0.5)
		# run a little past each corner so the joints close
		var a0 := p0 - dir * (w * 0.5)
		var a1 := p1 + dir * (w * 0.5)
		st.set_color(colr)
		for i in steps:
			var u0 := a0.lerp(a1, float(i) / steps)
			var u1 := a0.lerp(a1, float(i + 1) / steps)
			var q := [u0 + side, u0 - side, u1 - side, u1 + side]
			var v: Array[Vector3] = []
			for pt in q:
				v.append(Vector3(pt.x, Terrain.height_at(pt.x, pt.y) + lift, pt.y))
			st.add_vertex(v[0]); st.add_vertex(v[1]); st.add_vertex(v[2])
			st.add_vertex(v[0]); st.add_vertex(v[2]); st.add_vertex(v[3])
	mi.mesh = st.commit()
	stats.ground_builds = int(stats.ground_builds) + 1
	stats.ground_hexes = hexes
	stats["ground_edges"] = edges.size()
