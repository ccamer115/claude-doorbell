extends RefCounted
## BUYMENU V70: the requisition's door for walk-in rows (spawn.walk_in = true: the grey Bastion). Fiction: a video game.
## A walk-in row is bought like a vehicle (price, a free pad of its class, one at a time) but nobody is seated: the buyer is set down on its side step and walks aboard.
## It is not a PhysicsBody3D and has no driver's door, so request()'s seat path is skipped. It is not in req.spawned (clear/snapshot/restore are for vehicles).
## Single player only: a LAN seat is refused (the greybox is not synced).
const Cfg := preload("res://fps/v58/req/cfg.gd")
const PointsV58 := preload("res://fps/points/points.gd")

static var out: Array = []   ## every walk-in body still in the world


static func is_walkin(row: Dictionary) -> bool:
	return bool((row.get("spawn", {}) as Dictionary).get("walk_in", false))


static func request_walkin(req: Node, seat: String, row: Dictionary) -> Dictionary:
	var id := String(row.id)
	if seat.begins_with("net:"):
		return req._no(seat, id, "The %s is single player for now (not synced over LAN)" % String(row.name))
	var a: Dictionary = req._asker(seat)
	if a.is_empty():
		return req._no(seat, id, "No such seat: " + seat)
	if bool(a.seated):
		return req._no(seat, id, "You are already seated")
	for m in out:
		if m != null and is_instance_valid(m):
			return req._no(seat, id, "Only one %s: it is already out" % String(row.name))
	var price := int(row.get("price", 0))
	if not Cfg.unlimited() and PointsV58.ledger.points(seat) < price:
		return req._no(seat, id, "Not enough points (%s costs %d, you have %d)" % [String(row.name), price, PointsV58.ledger.points(seat)])
	var f: GDScript = req.factory_of(row)
	var need: Vector3 = f.size(row.spawn)
	if not Cfg.class_here(String(row.pad_class)):
		return req._no(seat, id, String(Cfg.val("no_pad_text", "No pad big enough here")))
	var found: Dictionary = req.find_pad(String(row.pad_class), need, a.pos, a.node)
	if (found.pad as Dictionary).is_empty():
		return req._no(seat, id, "No free pad: " + String(found.blocker))
	var pad: Dictionary = found.pad
	var pose: Transform3D = req.pad_pose(pad)
	var m: Node3D = f.make(req.game, row.spawn, pose)
	if m == null:
		return req._no(seat, id, "%s could not be made" % String(row.name))
	if not Cfg.unlimited():
		PointsV58.ledger.spend(seat, "requisition " + id, price)
	m.set_meta("req_v58", {"item": id, "pad": String(pad.id), "seat": seat})
	out.append(m)
	if a.kind == "player":   # set down beside the starboard side step (meta side_entry: step top 1.0 m, door sill 2.96 m), facing the hull
		req.game.player.global_position = m.to_global(Vector3(-18.0, 2.0, -9.0))
		req.game.player.reset_physics_interpolation()
	var why := "Delivered to pad %s · walk aboard by the side step" % String(pad.id)
	req.stats.spawned = int(req.stats.spawned) + 1
	req.requests.append({"seat": seat, "item": id, "ok": true, "reason": why, "pad": String(pad.id), "ms": Time.get_ticks_msec(), "spawn_ms": 0.0})
	return {"ok": true, "reason": why, "vehicle": m, "pad": String(pad.id)}
