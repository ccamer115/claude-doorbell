extends SceneTree
## V68 REQINSIDE gauge (10 Dec 2026): the requisition terminals inside the Vehicle Depot and the Air Pad, in the desert survival game as PLAY.bat runs it
## (S4g flags on) with REACH_REQINSIDE_V68=on. Fiction: a video game.
## Rows:
##   RI-SWITCH  reqinside.on() (the switch and s4gpads_v67 both on)
##   RI-INSIDE  two terminals; each has a building roof overhead (a layer-1 ray up from 1 m hits AnvilBody within 8 m) and stands on a floor (ray down: within 0.3 m)
##   RI-PATH    the walk in is open: rays at knee and chest height along door-outside -> door-inside -> terminal front hit nothing (the terminal's own body excluded)
##   RI-PROMPT  standing 1.4 m in front of each terminal, the E prompt is the requisition's (ship_systems.nearby id "req") and E opens the menu
##   RI-BUY     from each terminal, one buy through req.request: a body stands on a pad within 90 m of that terminal, the player is seated in it
##   RI-LOOK    each terminal has its light and its door sign
## Red controls: REACH_REQINSIDE_CONTROL=outside (RI-INSIDE fails) | REACH_REQINSIDE_V68=off (RI-SWITCH, RI-INSIDE, RI-LOOK fail).
const PATHS := {   ## building-frame points (metres) for RI-PATH: outside the door, just inside it, then the terminal front is added
	"depot": [[11.8, 1.0, 21.0], [11.8, 1.0, 15.6]],
	"airpad": [[28.5, 20.0, 25.0], [28.5, 20.0, 20.8]],
}
var game
var fails := 0


func _initialize() -> void:
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(500.0).timeout.connect(func():
		print("REQINSIDE: FAIL (watchdog)")
		quit(3))
	_run.call_deferred()


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _check(name: String, ok: bool, msg: String) -> void:
	print("REQINSIDE row %s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _ray(a: Vector3, b: Vector3, ex: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	q.exclude = ex
	return root.get_world_3d().direct_space_state.intersect_ray(q) if root.get_world_3d() != null else game.get_world_3d().direct_space_state.intersect_ray(q)


func _name(hit: Dictionary) -> String:
	return String((hit.collider as Node).name) if not hit.is_empty() and hit.collider != null else "-"


func _run() -> void:
	await _f(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("REQINSIDE dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	await _f(30)
	var RI = load("res://fps/v68/reqinside/reqinside.gd")
	var Req = load("res://fps/v58/req/req.gd")
	var P = load("res://fps/points/points.gd")
	var seat := String(P.local_seat)
	print("REQINSIDE switches reqinside %s pads %s control '%s' stats %s" % [str(RI.flag("reqinside_v68")), str(load("res://fps/v67/s4g/s4g.gd").pads_on()), RI.control(), str(RI.stats)])
	_check("RI-SWITCH", RI.on(), "on() %s" % str(RI.on()))
	var r = Req.of(game)
	var cons: Array = r.consoles if r != null else []
	# INSIDE
	var imsg := []
	var iok := cons.size() == 2
	for c in cons:
		var h: Node3D = c.node
		var p := h.global_position
		var body := h.find_children("*", "StaticBody3D", true, false)
		var ex: Array[RID] = []
		for b in body:
			ex.append((b as CollisionObject3D).get_rid())
		var up := _ray(p + Vector3.UP * 1.0, p + Vector3.UP * 9.0, ex)
		var dn := _ray(p + Vector3.UP * 0.5, p + Vector3.DOWN * 2.0, ex)
		var roof := not up.is_empty() and _name(up) == "AnvilBody"
		var floor_ok := not dn.is_empty() and absf((dn.position as Vector3).y - p.y) < 0.3
		var aabb := AABB()
		for m in h.find_children("*", "MeshInstance3D", true, false):
			aabb = aabb.merge((m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()) if aabb.size != Vector3.ZERO else (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		imsg.append("%s at %s yaw %.0f: roof %s (%s at %s) floor %s (%s) art size %s" % [String(c.id), str(p.snapped(Vector3.ONE * 0.01)), rad_to_deg(h.rotation.y), str(roof), _name(up),
			str((up.position as Vector3).y - p.y).pad_decimals(2) if not up.is_empty() else "-", str(floor_ok), str((dn.position as Vector3).y).pad_decimals(2) if not dn.is_empty() else "-", str(aabb.size.snapped(Vector3.ONE * 0.01))])
		iok = iok and roof and floor_ok
	_check("RI-INSIDE", iok, "%d terminals: %s" % [cons.size(), "; ".join(imsg)])
	# PATH
	var pmsg := []
	var pok := cons.size() == 2
	for c in cons:
		var h: Node3D = c.node
		var row := {}
		for d in RI.value("consoles", []):
			if String(d.id) == String(c.id):
				row = d
		var xf = RI.building_xf(String(row.get("building", "")))
		if xf == null or not PATHS.has(String(c.id)):
			pok = false
			pmsg.append("%s: no path" % String(c.id))
			continue
		var pts: Array = []
		for l in PATHS[String(c.id)]:
			pts.append((xf as Transform3D) * Vector3(float(l[0]), float(l[1]), float(l[2])))
		pts.append(h.global_position + h.global_transform.basis.z * 1.4)
		var ex: Array[RID] = []
		for b in h.find_children("*", "StaticBody3D", true, false):
			ex.append((b as CollisionObject3D).get_rid())
		var blocked := []
		for i in range(pts.size() - 1):
			for hgt in [0.5, 1.5]:
				var a: Vector3 = pts[i]
				var b: Vector3 = pts[i + 1]
				var fa := Vector3(a.x, h.global_position.y + hgt, a.z)
				var fb := Vector3(b.x, h.global_position.y + hgt, b.z)
				var hit := _ray(fa, fb, ex)
				if not hit.is_empty():
					blocked.append("leg %d h %.1f hits %s at %s" % [i, hgt, _name(hit), str((hit.position as Vector3).snapped(Vector3.ONE * 0.1))])
		pmsg.append("%s: %s" % [String(c.id), "clear" if blocked.is_empty() else ", ".join(blocked)])
		pok = pok and blocked.is_empty()
	_check("RI-PATH", pok, "; ".join(pmsg))
	# PROMPT + BUY
	var ss = game.get("ship_systems")
	var prmsg := []
	var prok := cons.size() == 2 and ss != null
	var bmsg := []
	var bok := cons.size() == 2
	var listed: Array = Req.listed()
	for c in cons:
		var h: Node3D = c.node
		var front := h.global_position + h.global_transform.basis.z * 1.4 + Vector3.UP * 0.2
		game.player.global_position = front
		game.player.reset_physics_interpolation()
		game.player.velocity = Vector3.ZERO
		await _f(10)
		var near: Dictionary = ss.nearby() if ss != null else {}
		var used: bool = ss.use() if ss != null and String(near.get("id", "")) == "req" else false
		await _f(4)
		var st := String(r.state) if r != null else "?"
		prmsg.append("%s: nearby '%s' use %s state %s" % [String(c.id), String(near.get("id", "")), str(used), st])
		prok = prok and String(near.get("id", "")) == "req" and st == "browsing"
		if r != null and st != "closed" and r.has_method("close_button"):
			r.close_button()
			await _f(4)
		# one buy from here: the cheapest row whose pad class sits at this building
		var want := ["small", "medium", "large"] if String(c.id) == "depot" else ["air"]
		var pick := {}
		for row in listed:
			if String(row.get("id", "")) == "marines" or not want.has(String(row.get("pad_class", ""))):
				continue
			if pick.is_empty() or int(row.get("price", 0)) < int(pick.get("price", 0)):
				pick = row
		if pick.is_empty():
			bok = false
			bmsg.append("%s: nothing to buy" % String(c.id))
			continue
		var res: Dictionary = r.request(seat, String(pick.id))
		for k in 240:
			await physics_frame
			if String(game.possession.mode) != "ON_FOOT":
				break
		var v = res.get("vehicle")
		var vp: Vector3 = (v as Node3D).global_position if v != null and is_instance_valid(v) else Vector3.INF
		var dist := Vector2(vp.x, vp.z).distance_to(Vector2(h.global_position.x, h.global_position.z)) if vp != Vector3.INF else INF
		var seated := String(game.possession.mode) != "ON_FOOT"
		bmsg.append("%s: %s ok %s pad %s at %.0f m, seated %s, reason '%s'" % [String(c.id), String(pick.id), str(res.get("ok")), String(res.get("pad", "")), dist, str(seated), String(res.get("reason", ""))])
		bok = bok and v != null and dist < 90.0 and seated
		if seated:
			if not game.possession.exit_vehicle():
				game.possession.release()
			await _f(10)
	_check("RI-PROMPT", prok, "; ".join(prmsg))
	_check("RI-BUY", bok, "; ".join(bmsg))
	# LOOK
	var lmsg := []
	var lok := cons.size() == 2
	for c in cons:
		var h: Node3D = c.node
		var lamp := h.find_child("ReqInsideLight", false, false)
		var sign := h.find_child("ReqInsideSign_" + String(c.id), false, false)
		lmsg.append("%s: light %s sign %s%s" % [String(c.id), str(lamp != null), str(sign != null), (" at " + str((sign as Node3D).global_position.snapped(Vector3.ONE * 0.1))) if sign != null else ""])
		lok = lok and lamp != null and sign != null
	_check("RI-LOOK", lok, "; ".join(lmsg))
	print("REQINSIDE: %s (%d fail rows)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
