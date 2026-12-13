extends RefCounted
## BUYMENU V70 (Costa 13 Dec 15:00Z: "get it in by tonight"): the requisition factory of the grey Bastion (Claude 2's Mammoth greybox GB3c, fps/v68/mammoth).
## Fiction: a video game. spawn = {"factory": this file, "walk_in": true}. The greybox is a walk-in structure (lifts, ramps, turret pose, no driver's seat), so the
## requisition's walk-in door (fps/v70/buy/walkin.gd) delivers it, not request()'s seat path. Gated by the greybox's own switch mammoth_greybox_v68 (data/v68/mammoth_greybox.json,
## env REACH_MAMMOTH_GREYBOX_V68): off = the card is not listed and nothing of the Mammoth loads.
const MammothGB := preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const SIZE := Vector3(38.8, 37.5, 86.2)   ## the drawn hull's bounds (Mammoth_GB.glb: x +-19.37, y -0.29..37.45, z +-43.06)


static func available(_spawn: Dictionary) -> bool:
	return MammothGB.on() and FileAccess.file_exists(MammothGB.DIR + "Mammoth_GB.glb")


static func size(_spawn: Dictionary) -> Vector3:
	return SIZE


static func resources(_spawn: Dictionary) -> Array:
	return []   # the greybox reads its GLBs at run time (GLTFDocument), not through the resource loader


static func make(game: Node, _spawn: Dictionary, pose: Transform3D) -> Node3D:
	if game == null:
		return null
	var m = MammothGB.spawn(game, pose)
	if m != null:
		m.snap()   # every part at its rest pose now (ramps down, lift at the bay)
	return m
