## V70 PADMERGE (padmerge_v70; AA5 draw budget at demo scale, cut 1, Claude2 cloud 15 Dec 2026). Fiction: a video game.
## Cause (AA5 frozen-frame render, survival with 3 craft + 140 soldiers): the requisition pad marks (ReqV58/ReqPads) were the biggest single share,
## 61 draws (18 in the shadow pass) for 45 nodes: every pad outline and every nose chevron was its own MeshInstance3D with its own ImmediateMesh
## AND its own new StandardMaterial3D (ship_builder.lines), so nothing could share a draw.
## On: req._build_pads hands every outline and chevron to one builder; all their line segments go into ONE ImmediateMesh (PRIMITIVE_LINES, the
## same points in the same order) with ONE material made by the same ship_builder.material(colour, unshaded) call. The labels are untouched.
## Same picture: identical opaque unshaded lines of one colour; only the number of draws changes (gauge tests/v70padmerge: rendered frame
## pixels on == off). Off: one node per line strip exactly as before. Env REACH_PADMERGE_V70=on|off wins (read once).
## REACH_PADMERGE_CONTROL=dropnose (gauge red only): the merged mesh leaves out the nose chevrons (the picture must differ).
extends RefCounted

const PATH := "res://data/v70/padmerge.json"
static var override := -1   ## gauges: 1 on, 0 off, -1 = env, then data
static var _v := -1
static var control := OS.get_environment("REACH_PADMERGE_CONTROL").strip_edges().to_lower()
static var stats := {"merged_strips": 0, "nodes": 0}

var _strips: Array = []
var _noses: Array = []


static func on() -> bool:
	if override >= 0:
		return override == 1
	if _v < 0:
		var e := OS.get_environment("REACH_PADMERGE_V70").strip_edges().to_lower()
		if e == "on" or e == "off":
			_v = 1 if e == "on" else 0
		else:
			_v = 1 if SwReadV70.flag(PATH, "padmerge_v70", false) else 0
	return _v == 1


## one line strip (the points as ship_builder.lines takes them); nose = the chevron (only the red control treats it apart)
func add(points: Array, nose := false) -> void:
	if points.size() >= 2:
		(_noses if nose else _strips).append(points)


## the one node: every strip's segments, strips in the order they were added (outline, chevron, next pad ...), as lines() would have drawn them
func build(world: Node, color: Color, parent: Node3D) -> MeshInstance3D:
	var all: Array = []
	var ni := 0
	for s in _strips:
		all.append(s)
		if ni < _noses.size():   # the pads add outline then chevron: keep that order
			if control != "dropnose":
				all.append(_noses[ni])
			ni += 1
	if all.is_empty():
		return null
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, world.material(color, true))
	for pts in all:
		for i in range((pts as Array).size() - 1):
			mesh.surface_add_vertex(pts[i])
			mesh.surface_add_vertex(pts[i + 1])
	mesh.surface_end()
	var node := MeshInstance3D.new()
	node.name = "PadLinesV70"
	node.mesh = mesh
	parent.add_child(node)
	stats.merged_strips = int(stats.merged_strips) + all.size()
	stats.nodes = int(stats.nodes) + 1
	return node
