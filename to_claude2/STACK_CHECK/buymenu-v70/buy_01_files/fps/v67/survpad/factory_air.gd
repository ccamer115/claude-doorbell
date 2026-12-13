extends RefCounted
## V67S4e SURVPAD: the requisition factory for an aircraft (Costa 14:06Z: "buy/spawn aircraft ... on the floor and clear of collision"). Fiction: a video game.
## spawn = {"factory": this file, "craft": <craftw1 id>, "size": [w, h, l]}. In survival with survclear the put-away craft of that id comes back (one per craft:
## a second buy of the same craft is refused, 'could not be made'; a newly built craft did not lift in the gate). Either way the desert node's _put stands it on its gear on the floor under it.
## In the picture tool's studio (no aircraft list) it returns the craft's own package model.
const SurvPad := preload("res://fps/v67/survpad/survpad.gd")
const CraftW1 := preload("res://fps/v66/craftw1/loader.gd")


static func available(spawn: Dictionary) -> bool:
	return not CraftW1.row(String(spawn.get("craft", ""))).is_empty() or load("res://fps/v67/s4g/s4g.gd").craft_listed(String(spawn.get("craft", "")))   # V67S4g: the parked craft without a CraftW1 row (Drawbridge, Sabre, Banshees)


static func size(spawn: Dictionary) -> Vector3:
	var s: Array = spawn.get("size", [10.0, 5.0, 12.0])
	return Vector3(float(s[0]), float(s[1]), float(s[2]))


static func resources(_spawn: Dictionary) -> Array:
	return []


static func make(game: Node, spawn: Dictionary, pose: Transform3D) -> Node3D:
	var id := String(spawn.get("craft", ""))
	if game == null or id == "":
		return null
	if game.get("aircraft") == null:   # the picture studio
		var m := String(CraftW1.row(id).get("model", spawn.get("model", "")))   # V67S4g: the row's own model when CraftW1 has none
		var fm: Dictionary = load("res://fps/v66/ffx02/loader.gd").model(id)   # BUYMENU V70: the picture shows the model the game flies (the FFX02 swap, e.g. Trebuchet E2), not the old craft scene
		if String(fm.get("model", "")) != "" and ResourceLoader.exists(String(fm.model)):
			m = String(fm.model)
		if m == "" or not ResourceLoader.exists(m):
			return null
		var inst: Node3D = (load(m) as PackedScene).instantiate()
		game.add_child(inst)
		inst.transform = pose
		return inst
	var c: Node3D = null
	for a in game.aircraft:
		if a != null and is_instance_valid(a) and a.has_meta("survclear_v67") and String(a.get("actor_id")) == id:
			c = a
			break
	if c != null:
		SurvPad.restore(c)
	else:   # V67S4g: say why (one of each)
		load("res://fps/v67/s4g/s4g.gd").why = "Only one %s: it is already out (or lost)" % String(spawn.get("name", id.capitalize()))
		return null   # run S_red_clearoff 14:2xZ: a NEW craft built here stood on the pad but did not lift (Space 5 s: 0.0 m); no half-working craft: none to sell
	var dn = SurvPad.desert.get_ref() if SurvPad.desert != null else null
	if dn != null:
		dn._put(c, pose.origin, pose.basis.get_euler().y)
	else:
		c.global_transform = pose
	return c
