## V70 HITFILL (hitfill_v70, data/v70/hitfill.json). Fiction: a video game; "hits" are hit points in a simulation.
## Extra soldier hit boxes on parts the 10 standard boxes miss (Highborn chest, neck, lower leg). Off = the standard boxes only.
## soldier._build_hitboxes asks extra(type) once per soldier at setup: {part name: hit kind}; empty when off or the type is not listed.
extends RefCounted

const PATH := "res://data/v70/hitfill.json"
static var _doc = null
static var _on := -1


static func _load() -> Dictionary:
	if _doc == null:
		_doc = {}
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


static func on() -> bool:   ## data only (R-T30-28: no new REACH_ launch names); flip data/v70/hitfill.json to turn it off
	if _on < 0:
		_on = 1 if bool((_load().get("flags", {}) as Dictionary).get("hitfill_v70", false)) else 0
	return _on == 1


static func extra(type_name: String) -> Dictionary:
	if not on():
		return {}
	var types: Dictionary = (_load().get("values", {}) as Dictionary).get("types", {})
	return types.get(type_name, {})


## the hit kind of an extra box (rule = its row in values.types.<type>)
static func kind(rule) -> String:
	return String((rule as Dictionary).get("kind", "torso")) if rule is Dictionary else String(rule)


## Trim an extra box (AABB in its part's frame) so it never covers a standard box. built: part name -> [part node, box AABB in that
## part's frame], for every box made so far. Uses the rest pose (setup time), so both frames are the model's own; the parts' frames are
## axis-aligned with the body (Y up) on the Highborn files, which is what top_below / x_inside assume. Returns an empty AABB if nothing is left.
static func clip(box: AABB, node: Node3D, rule, built: Dictionary) -> AABB:
	if not (rule is Dictionary):
		return box
	var inv: Transform3D = node.global_transform.affine_inverse()
	var tb := String((rule as Dictionary).get("top_below", ""))
	if tb != "" and built.has(tb):
		var o: AABB = (inv * (built[tb][0] as Node3D).global_transform) * (built[tb][1] as AABB)
		var top := minf(box.end.y, o.position.y)
		box.size.y = top - box.position.y
	for pn in (rule as Dictionary).get("x_inside", []):
		if not built.has(pn):
			continue
		var o: AABB = (inv * (built[pn][0] as Node3D).global_transform) * (built[pn][1] as AABB)
		if o.get_center().x > box.get_center().x:
			box.size.x = minf(box.end.x, o.position.x) - box.position.x
		else:
			var lo := maxf(box.position.x, o.end.x)
			box.size.x = box.end.x - lo
			box.position.x = lo
	if box.size.x <= 0.0 or box.size.y <= 0.0 or box.size.z <= 0.0:
		return AABB()
	return box
