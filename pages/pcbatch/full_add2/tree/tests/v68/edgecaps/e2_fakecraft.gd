extends StaticBody3D
## EDGECAPS_V68 E2 probe, bare mode (Claude2, 8 Dec 2026). Test code only. Fiction: a video game.
## A stand-in for a parked Vulture (the Trebuchet E2) with the members fps/v66/craftw1/aboard.gd reads: actor_id, model (null: no ramp clip; the
## collision file's walk list already has the ramp down), flight_state, support_count(). Its shell is the collision file's "parts" as convex
## shapes on layer 4, mask 1 (as the model-only dump of the parked E2 on the laptop: hull boxes matched the file to 1.4 mm). The 4 gear boxes are
## left out (x +-4.5 m and beyond, away from every floor the probe walks).
var actor_id := "vulture"
var model = null
var flight_state := "parked"
var in_space := false   ## ADD2: the real craft (fps/actors/dropship/controller.gd) has it; without it vulsettle.gd:14 bool(null) errors every physics tick


func support_count() -> int:
	return 4


func build(col: Dictionary) -> void:
	collision_layer = 4
	collision_mask = 1
	for pts in col.get("parts", []):
		var v := PackedVector3Array()
		for p in pts:
			v.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
		var s := ConvexPolygonShape3D.new()
		s.points = v
		var cs := CollisionShape3D.new()
		cs.shape = s
		add_child(cs)
