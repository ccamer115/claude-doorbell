extends "res://tests/v67s4_beetlegun/probe_beetlegun.gd"
## V68 BLASTWALL gauge (blastwall_v68). Same boot as the BEETLEGUN probes (real desert game, menu closed, drop-in cleared); run with --gate=player (the base
## probe's health clamp is off for that gate; this file replaces its body).
## Stage: the player on foot on open sand; a 12 x 16 m, 0.6 m thick wall (one ConcavePolygonShape3D, backface on, layer 1: the Anvil wall chunks' build)
## 1.5 m in front of him; one Amalgam and one MAD soldier beside him behind the same wall; a parked MAD vehicle beside them (hp 1e6); the blast point B is
## 3 m in front of him on the far side of the wall, 0.2 m above the sand. Every blast path is fired at B by calling its own code, once with the wall
## (WALL) and once with the wall's layer cleared (OPEN):
##   bomb     surv.gd _burst (Dragonfly bomb, host)         R 12, D 90 (no one dies, so the OFF numbers stay comparable)
##   mortar   crew_v58.gd _splash (Amalgam plasma mortar)     R 8,  D 120
##   pgren    foefire_v58.gd _explode (Amalgam plasma grenade, data radius)
##   frag     arms_v58.gd _explode (the player's own frag; self damage x0.35, Amalgam soldiers)
##   vehboom  vehdmg_v58.gd _blast (vehicle / craft explosion) R 10, D 140
##   basegun  baseguns.gd _explode (survival heavy gun; Amalgam soldiers only) R 7, D 180
##   shell    blastwall.col_ok on the Amalgam soldier's hitbox (the tank / Warthog / Trebuchet sphere bursts' soldier gate), struck and not struck
## Lines:
##   BW-NUM <case> <phase> player <taken> shield_in <x> soldier_cov <x> soldier_unsc <x> veh <x>   (the OFF identity rows diff these)
##   BW-WALL    behind the wall: 0 player damage (health + shield) and 0 soldier damage on every path that reaches them
##   BW-OPEN    in the open: every path still hurts the player and/or soldiers as before
##   BW-SHIELD  every OPEN player hit went through the shield door (5 paths); with the feel director live the shield took some of it
##   BW-SHELL   col_ok: false behind the wall, true in the open, true when struck
##   BW-RULE21  the vehicle behind the wall still loses hit points (blasts still hurt vehicles; nothing immune)
## Reds: REACH_BLASTWALL_V68=off (WALL, SHIELD, SHELL FAIL), REACH_BLASTWALL_CONTROL=nolos (WALL, SHELL FAIL), noshield (SHIELD FAIL).
## Test code only. Fiction: a video game.

const BW := preload("res://fps/v68/blastwall/blastwall.gd")
const FeelBus := preload("res://fps/v64/feel/feel_bus.gd")
const Foe := preload("res://fps/v58/foefire_v58.gd")

var res := {}   # case -> phase -> {player, shield_in, cov, unsc, veh}


func _soldier(team: String, avoid) -> Node3D:
	for s in game.soldiers.soldiers:
		if is_instance_valid(s) and s.alive and String(s.team) == team and s != avoid and String(s.get("role")) != "dummy":
			return s
	return null


func _pool(s) -> float:
	return float(s.hp) + float(s.shield) if s != null and is_instance_valid(s) else 0.0


func _arms() -> Node:
	for c in game.get_children():
		var sc = c.get_script()
		if sc != null and String((sc as Script).resource_path).ends_with("arms_v58.gd"):
			return c
	return null


func _gate_player() -> void:
	print("BW setup: blastwall %s (env '%s', control '%s'), feel director live %s, vehdmg %s" % [BW.on(), OS.get_environment("REACH_BLASTWALL_V68"), BW.control(), FeelBus.live(), VehDmg.on()])
	var beetle := _beetle()
	var pl: Node3D = game.player
	var fwd := -beetle.global_basis.z if beetle != null else Vector3.FORWARD
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP)
	var base := (beetle.global_position if beetle != null else pl.global_position) + fwd * 120.0
	base.y = Terrain.height_at(base.x, base.z) + 1.0
	# the wall (as probe_beetlefix / anvil_layout's merged chunks)
	var wc := base + fwd * 1.5 + Vector3(0, 4.0, 0)
	var hx := right * 6.0
	var hy := Vector3(0, 8.0, 0)
	var hz := fwd * 0.3
	var c := []
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				c.append(wc + hx * sx + hy * sy + hz * sz)
	var quads := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	var faces := PackedVector3Array()
	for q in quads:
		faces.append_array([c[q[0]], c[q[1]], c[q[2]], c[q[0]], c[q[2]], c[q[3]]])
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	var wall := StaticBody3D.new()
	wall.name = "BWWall"
	wall.collision_layer = 1
	wall.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = sh
	wall.add_child(cs)
	game.add_child(wall)
	var B := base + fwd * 3.0
	B.y = Terrain.height_at(B.x, B.z) + 0.2
	var unsc := _soldier("unsc", null)
	var cov := _soldier("cov", null)
	if cov == null:   # the nowaves desert has no Amalgam on foot: a second MAD soldier stands in as one (team only; the loops filter on team)
		cov = _soldier("unsc", unsc)
		if cov != null:
			cov.team = "cov"
			print("BW stage: soldier %d stands in as Amalgam" % int(cov.id))
	var veh: Node3D = null
	for v in game.veh58:
		if is_instance_valid(v) and v != beetle and VehDmg.is_vehicle(v) and not bool(v.get("occupied")) and String(v.get("actor_id")) in ["scorpion", "warthog", "rover", "grizzly"]:
			veh = v
			break
	if veh != null:
		veh.set("freeze_mode", RigidBody3D.FREEZE_MODE_KINEMATIC)
		veh.set("freeze", true)
	var crew = game.soldiers.get_node_or_null("CrewV58")
	var arms := _arms()
	var surv = load("res://fps/v67/survival/surv.gd").new()
	surv.game = game
	var bg = load("res://fps/v67/survival/baseguns.gd").new()
	bg.game = game
	print("BW stage: base %s B %s, cov %s, unsc %s, veh %s, crew %s, arms %s" % [str(base.round()), str(B.round()), cov != null, unsc != null, veh.name if veh != null else "-", crew != null, arms != null])
	var cases := ["bomb", "mortar", "pgren", "frag", "vehboom", "basegun"]
	for ph in ["WALL", "OPEN"]:
		wall.collision_layer = 1 if ph == "WALL" else 0
		await physics_frame
		await physics_frame
		res[ph] = {}
		for cname in cases:
			pl.global_position = base
			pl.velocity = Vector3.ZERO
			game.vitals.health = 100.0
			if FeelBus.live():
				FeelBus.d.p_shield = FeelBus.d.p_shield_max
			var sh0: float = float(FeelBus.d.p_shield) if FeelBus.live() else 0.0
			for s in [cov, unsc]:
				if s != null:
					s.hp = 5000.0
					s.shield = 0.0
			if cov != null:
				cov.global_position = base + right * 1.5
			if unsc != null:
				unsc.global_position = base - right * 1.5
			if veh != null:
				veh.global_transform.origin = base + right * 4.5 + Vector3(0, 0.5, 0)
				var vs: Dictionary = VehDmg.st(veh)
				vs.hp = 1.0e6
				vs.max = 1.0e6
			await physics_frame
			if bool(game.get("paused")):
				game.set_paused(false)
			var c0 := _pool(cov)
			var u0 := _pool(unsc)
			var v0 := float(VehDmg.st(veh).hp) if veh != null else 0.0
			var si0 := float(BW.stats.shield_in)
			match cname:
				"bomb":
					surv._burst(B, 12.0, 90.0, {"id": -3100}, false)
				"mortar":
					if crew != null and cov != null:
						crew._splash({"veh": Node3D.new(), "team": "cov"}, cov, {"radius": 8.0, "damage": 120.0, "gun": "Plasma mortar"}, B, true, 0)
				"pgren":
					Foe._explode(game.soldiers, {"pos": B, "thrower": -5, "team": "cov", "stuck_to": null, "node": null})
				"frag":
					if arms != null:
						arms._explode({"type": "frag", "pos": B, "stuck_to": null, "first_hit": null, "release_pos": B, "release_vel": Vector3.ZERO, "age": 0.0, "node": null})
				"vehboom":
					VehDmg._blast(game, null, beetle, B, 10.0, 140.0, {"id": -1}, false)
				"basegun":
					bg._explode(B, 7.0, 180.0)
			var shd: float = (sh0 - float(FeelBus.d.p_shield)) if FeelBus.live() else 0.0
			var r := {"player": (100.0 - float(game.vitals.health)) + maxf(0.0, shd), "shield_in": float(BW.stats.shield_in) - si0,
				"cov": c0 - _pool(cov), "unsc": u0 - _pool(unsc), "veh": (v0 - float(VehDmg.st(veh).hp)) if veh != null else 0.0}
			res[ph][cname] = r
			print("BW-NUM %s %s player %.2f shield_in %.2f soldier_cov %.2f soldier_unsc %.2f veh %.2f (paused %s, mode %s)" % [cname, ph, r.player, r.shield_in, r.cov, r.unsc, r.veh, str(game.get("paused")), String(game.possession.mode)])
			for s in [cov, unsc]:
				if s != null and not s.alive:
					print("BW note: a soldier died in %s %s" % [cname, ph])
		# the shell bursts' soldier gate
		var hb: Node = null
		if cov != null:
			cov.global_position = base + right * 1.5
			await physics_frame
			for n in game.find_children("*", "CollisionObject3D", true, false):
				if (n as Object).has_meta("m02_soldier") and (n as Object).get_meta("m02_soldier") == cov:
					hb = n
					break
		res[ph]["shell"] = [BW.col_ok(game, hb, B, false), BW.col_ok(game, hb, B, true)] if hb != null else []
		print("BW-NUM shell %s col_ok %s" % [ph, str(res[ph]["shell"])])
	wall.queue_free()
	surv.free()
	bg.free()
	# gates
	var W: Dictionary = res.WALL
	var O: Dictionary = res.OPEN
	var leak := []
	var dead := []
	for cname in cases:
		var w: Dictionary = W[cname]
		var o: Dictionary = O[cname]
		if float(w.player) > 0.001 or float(w.cov) > 0.001 or float(w.unsc) > 0.001:
			leak.append("%s(p %.1f c %.1f u %.1f)" % [cname, float(w.player), float(w.cov), float(w.unsc)])
		if float(o.player) + float(o.cov) + float(o.unsc) <= 0.001:
			dead.append(cname)
	_check("BW-WALL", leak.is_empty(), "behind the wall, leaks: %s" % (", ".join(leak) if not leak.is_empty() else "none"))
	_check("BW-OPEN", dead.is_empty(), "in the open, paths that hurt nobody: %s" % (", ".join(dead) if not dead.is_empty() else "none"))
	var ps := ["bomb", "mortar", "pgren", "frag", "vehboom"]
	var thru := 0
	for cname in ps:
		if float(O[cname].shield_in) > 0.0:
			thru += 1
	var took := 0.0
	for cname in ps:
		took += float(O[cname].player)
	_check("BW-SHIELD", thru == ps.size() and (not FeelBus.live() or float(BW.stats.shield_out) < float(BW.stats.shield_in)), "open player hits through the shield door %d/%d, in %.1f, after the shield %.1f (director live %s), player took %.1f" % [thru, ps.size(), float(BW.stats.shield_in), float(BW.stats.shield_out), FeelBus.live(), took])
	var sw: Array = W.shell
	var so: Array = O.shell
	_check("BW-SHELL", sw.size() == 2 and so.size() == 2 and not bool(sw[0]) and bool(sw[1]) and bool(so[0]) and bool(so[1]), "col_ok wall %s open %s (want [false, true] / [true, true])" % [str(sw), str(so)])
	var vh := 0
	for cname in cases:
		if float(W[cname].veh) > 0.0:
			vh += 1
	_check("BW-RULE21", veh == null or not VehDmg.on() or vh >= 3, "the vehicle behind the wall lost hit points on %d of %d paths (bar 3; vehdmg %s)" % [vh, cases.size(), VehDmg.on()])


func _finish() -> void:
	print("BW table:")
	for ln in lines:
		print("  " + ln)
	print("BW-STATS %s" % str(BW.stats))
	var red := not BW.on() or OS.get_environment("REACH_BLASTWALL_CONTROL") != ""
	print("BW-GAUGE: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" RED OK" if fails > 0 else " RED MISSED") if red else ""])
	quit(0 if fails == 0 else 1)
