# gpt-6.3-astra | Reasoning: high
extends SceneTree
## MERGE-02 S1 phase-1 gauges: BODY, HIT, GUN, DEPLOY, NET. Each prints `<GAUGE>: PASS|FAIL`; every arm has a red control.
##   godot --headless --fixed-fps 60 --path . --script res://tests/merge02/test_soldiers.gd -- [--arm=BODY|HIT|GUN|DEPLOY|NET] [--control=<name>]
## Controls (each must turn its own gauge red): BODY: no_hitbox | bad_hash ; HIT: flat_multipliers ; GUN: fast_plasma ;
##   DEPLOY: no_dupe_guard ; NET: drop_position.  (SPACING for soldiers is R1's AI-9: tests/merge02/test_ai.gd --req=AI-9.)
## Everything here is fiction (a video game).

const Lib := preload("res://tests/merge02/lib.gd")
const Sc := preload("res://tests/merge02/scenarios.gd")
const Cfg := preload("res://fps/merge02/cfg.gd")
const Dir := preload("res://fps/merge02/director.gd")
const Loader := preload("res://fps/merge02/ph_loader.gd")
const Weapon := preload("res://fps/merge02/weapon.gd")

var arm := ""
var control := ""
var results: Dictionary = {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
	create_timer(240.0).timeout.connect(func():
		print("[FAIL] WATCHDOG: test_soldiers ran past 240 s")
		quit(3))
	_run.call_deferred()


func _check(g: String, ok: bool, msg: String) -> void:
	if not results.has(g):
		results[g] = true
	if not ok:
		results[g] = false
	print("[%s] %s %s" % ["PASS" if ok else "FAIL", g, msg])


func _want(g: String) -> bool:
	return arm == "" or arm == g


func _run() -> void:
	if control == "flat_multipliers":
		Cfg.override_doc = {"hit_multipliers": {"head": 1.0, "torso": 1.0, "arm": 1.0, "leg": 1.0}}
	elif control == "fast_plasma":
		var g: Dictionary = (Cfg.doc().guns as Dictionary).duplicate(true)
		(g.plasma_rifle as Dictionary).rate = 14.0
		Cfg.override_doc = {"guns": g}
	elif control == "no_dupe_guard":
		Dir.control_no_dupe_guard = true
	if arm == "OFF":
		await _off()
		return
	var w: Dictionary = await Lib.world(self)
	var d: Node3D = w.director
	if _want("BODY"):
		await _body(d)
	if _want("HIT"):
		await _hit(d)
	if _want("GUN"):
		await _gun(d)
	if _want("DEPLOY"):
		await _deploy(d)
	if _want("NET"):
		await _net(d)
	var all_ok := true
	for g in results:
		print("%s: %s" % [g, "PASS" if results[g] else "FAIL"])
		if not results[g]:
			all_ok = false
	quit(0 if all_ok else 1)


## ---- OFF: with REACH_SOLDIERS_M02=off the scene is R23's: no director, no soldiers, no hangar props. Run it as
##   REACH_SOLDIERS_M02=off bash tools/v38_godot.sh shared S1_off --headless ... test_soldiers.gd -- --arm=OFF       (must print OFF: PASS)
## and without the variable (the control: the switch is not off, so OFF must print FAIL).
func _off() -> void:
	if OS.get_environment("REACH_SOLDIERS_M02").to_lower() == "off":
		load("res://fps/merge02/cfg.gd").override_doc["soldiers_m02"] = false
	var MC := load("res://fps/bridge/merged_cfg.gd")
	MC.merged = true
	var demo: Node3D = load("res://fps/systems/demo.gd").new()
	demo.name = "R23"
	demo.merged = true
	demo.force_qa = true
	root.add_child(demo)
	for i in 8:
		await physics_frame
	var props := 0
	for c in demo.world.get_children():
		if String(c.name).begins_with("M02Cover_"):
			props += 1
	_check("OFF", demo.soldiers == null, "no soldiers' director in the scene (REACH_SOLDIERS_M02=%s)" % OS.get_environment("REACH_SOLDIERS_M02"))
	_check("OFF", demo.find_child("MergeSoldiers", true, false) == null, "no MergeSoldiers node")
	_check("OFF", props == 0, "no hangar cover props (%d)" % props)
	print("OFF: %s" % ("PASS" if results["OFF"] else "FAIL"))
	quit(0 if results["OFF"] else 1)


## ---- BODY: placeholder bodies load, stand at their stated height, have all six hitboxes, files match the manifest ----------
func _body(d: Node3D) -> void:
	var doc: Dictionary = Cfg.doc()
	var x := -150.0
	for tid in doc.types:
		var def: Dictionary = doc.types[tid]
		var gun_id: String = String(def.guns[0])
		var s: Node = d.spawn_dummy(String(def.team), tid, Vector3(x, 0.05, -100.0), 0.0)
		x += 4.0
		_check("BODY", s != null, "%s spawns" % tid)
		if s == null:
			continue
		await Lib.frames(self, 2)
		var top := -1e9
		var bottom := 1e9
		for pn in ["Head", "Torso", "ArmL", "ArmR", "LegL", "LegR", "ShinL", "ShinR", "FootL", "FootR"]:      # V57_2 SOLDIERS: the shin and foot too, where the body has them (the legs end at the knee)
			if not s.parts.has(pn):
				continue
			var node: Node3D = s.parts[pn]
			var mi: MeshInstance3D = s._first_mesh(node)
			var box: AABB = mi.mesh.get_aabb()
			var gb: AABB = mi.global_transform * box
			top = maxf(top, gb.position.y + gb.size.y)
			bottom = minf(bottom, gb.position.y)
		var h := top - bottom
		_check("BODY", absf(h - float(def.height_m)) < float(def.height_m) * 0.04, "%s model height %.2f m vs data %.2f m" % [tid, h, float(def.height_m)])
		var want_hb := (6 + (4 if s.parts.has("ShinL") else 0)) if control != "no_hitbox" else 17       # V57_2 SOLDIERS: a body with elbows and knees has forearm and shin boxes too (4 more)
		var std_n: int = s.hitboxes.filter(func(x): return x.get("fill") != true).size()   # V70 HITFILL: standard boxes only
		_check("BODY", std_n == want_hb, "%s has %d hitboxes (want %d: head, torso, 2 arms, 2 legs)" % [tid, std_n, want_hb])
		var kinds := {}
		for hb in s.hitboxes:
			kinds[String((hb as Node).get_meta("part"))] = true
		_check("BODY", kinds.has("head") and kinds.has("torso") and kinds.has("arm") and kinds.has("leg"), "%s hitbox kinds %s" % [tid, str(kinds.keys())])
		_check("BODY", s.muzzle != null and s.gun_node != null, "%s's gun has a Muzzle" % tid)
	_check("BODY", Loader.load_failures.is_empty(), "no placeholder failed to load")
	var man = JSON.parse_string(FileAccess.get_file_as_string("res://assets/merge02/ph/MANIFEST.json"))
	for f in man.files:
		var bytes := FileAccess.get_file_as_bytes("res://assets/merge02/ph/" + String(f.file))
		var ctx := HashingContext.new()
		ctx.start(HashingContext.HASH_SHA256)
		ctx.update(bytes)
		var hex := ctx.finish().hex_encode()
		var want: String = String(f.sha256) if control != "bad_hash" else "00" + String(f.sha256).substr(2)
		_check("BODY", hex == want and String(f.status).begins_with("placeholder"), "%s sha256 + status in MANIFEST" % f.file)
	d.reset(1)


## ---- HIT: rays find head / torso / limb boxes, headshots hurt more by the stated multipliers ------------------------------
func _hit(d: Node3D) -> void:
	var doc: Dictionary = Cfg.doc()
	d.reset(2)
	await Lib.frames(self, 3)
	var s: Node = d.spawn_dummy("cov", "unsc_marine", Vector3(-100.0, 0.05, -100.0), 0.0)
	s.invulnerable = false
	await Lib.frames(self, 3)
	var space: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var h: float = float(doc.types.unsc_marine.height_m)
	# a ray from the front at the centre of each hitbox must find a box of that part (the boxes are the body's own mesh bounds)
	for hb in s.hitboxes:
		var c: Vector3 = (hb as Node3D).global_position
		var q := PhysicsRayQueryParameters3D.create(c + Vector3(0.0, 0.0, -3.0), c + Vector3(0.0, 0.0, 3.0), 32)
		var hit: Dictionary = space.intersect_ray(q)
		var part := "none" if hit.is_empty() else String(hit.collider.get_meta("part", "?"))
		var want := String((hb as Node).get_meta("part"))
		_check("HIT", part == want, "a ray at the centre of %s (%.2f m up) hits '%s' (want %s)" % [(hb as Node).name, c.y, part, want])
	var base := 10.0
	var hp0: float = s.hp
	var dealt_torso: float = s.take_damage(base, "torso", Vector3.ZERO, 0)
	s.hp = hp0
	var dealt_head: float = s.take_damage(base, "head", Vector3.ZERO, 0)
	s.hp = hp0
	var dealt_leg: float = s.take_damage(base, "leg", Vector3.ZERO, 0)
	_check("HIT", dealt_head >= dealt_torso * 2.5, "head does %.1f vs torso %.1f for the same %.0f (G13: x3.0)" % [dealt_head, dealt_torso, base])
	_check("HIT", dealt_leg < dealt_torso, "a limb does less (%.1f) than the torso (%.1f)" % [dealt_leg, dealt_torso])
	var n_head := 0
	var n_torso := 0
	s.hp = 100.0
	while s.alive and n_head < 100:
		s.take_damage(7.0, "head", Vector3.ZERO, 0)
		n_head += 1
	var s2: Node = d.spawn_dummy("cov", "unsc_marine", Vector3(-95.0, 0.05, -100.0), 0.0)
	s2.invulnerable = false
	while s2.alive and n_torso < 100:
		s2.take_damage(7.0, "torso", Vector3.ZERO, 0)
		n_torso += 1
	_check("HIT", n_head < n_torso, "a marine dies to %d head rounds vs %d torso rounds" % [n_head, n_torso])
	d.reset(1)


## ---- GUN: the numbers in the data are what the weapon does; Covenant plasma is slower than the UNSC rifle ------------------------
func _gun(d: Node3D) -> void:
	var doc: Dictionary = Cfg.doc()
	var rates := {}
	for gid in doc.guns:
		if String(gid).begins_with("_"):
			continue
		var gdef: Dictionary = doc.guns[gid]
		var wpn = Weapon.new()
		wpn.setup(gid, gdef)
		wpn.ammo = 100000
		var fired := 0
		var t := 0.0
		var dt := 1.0 / 60.0
		while t < 10.0:
			wpn.tick(dt)
			fired += wpn.pull(true, dt, false).size()
			t += dt
		var per_s := float(fired) / 10.0
		var want: float = float(gdef.rate) * float(int(gdef.get("pellets", 1))) * float(int(gdef.get("burst", 1)))
		rates[gid] = float(gdef.rate) * float(int(gdef.get("burst", 1)))
		_check("GUN", absf(per_s - want) < want * 0.2, "%s fires %.1f shots/s (data %.1f)" % [gid, per_s, want])
		var wnode: Node3D = Loader.instance(String(gdef.glb))
		_check("GUN", wnode != null and Loader.find(wnode, "Muzzle") != null, "%s has a placeholder mesh with a Muzzle" % gid)
		_check("GUN", (String(gdef.kind) == "hitscan") == (String(gdef.team) == "unsc"), "%s: UNSC fires rays, Covenant fires visible bolts (kind %s)" % [gid, gdef.kind])
	_check("GUN", float(rates.plasma_rifle) < float(rates.assault_rifle) * 0.75, "plasma rifle (%.1f/s) fires slower than the assault rifle (%.1f/s): R-T17-25" % [rates.plasma_rifle, rates.assault_rifle])
	_check("GUN", float(rates.plasma_pistol) < float(rates.plasma_rifle), "plasma pistol (%.1f/s) is the slowest Covenant gun" % rates.plasma_pistol)
	var pis = Weapon.new()
	pis.setup("plasma_pistol", doc.guns.plasma_pistol)
	var heavy := 0
	var t2 := 0.0
	while t2 < 3.0:
		pis.tick(1.0 / 60.0)
		for sh in pis.pull(true, 1.0 / 60.0, true):
			if sh.heavy:
				heavy += 1
		t2 += 1.0 / 60.0
	_check("GUN", heavy >= 1 and heavy <= 2, "the plasma pistol charges: %d heavy bolts in 3 s of held trigger" % heavy)


## ---- DEPLOY: lane D's hand-off puts 6 Covenant (1 Elite, 3 Grunts, 2 Jackals) out of the exits, once -------------------------------
func _deploy(d: Node3D) -> void:
	d.reset(3)
	await Lib.frames(self, 3)
	var exits: Array = []
	var base := Vector3(-120.0, 0.0, -125.0)
	for i in 6:
		exits.append(Transform3D(Basis.IDENTITY, base + Vector3(float(i) * 3.0 - 7.5, 0.0, 9.5)))
	var T := load("res://client/merge02/troops.gd") as GDScript
	T.deploy("gauge_spirit", 0, exits)
	await Lib.seconds(self, d, 4.0)
	var cov: Array = []
	for s in d.soldiers:
		if s.team == "cov" and s.alive:
			cov.append(s)
	_check("DEPLOY", cov.size() == 6, "6 Covenant out of one Spirit (got %d)" % cov.size())
	var counts := {}
	for s in cov:
		counts[s.type_id] = int(counts.get(s.type_id, 0)) + 1
	_check("DEPLOY", counts.get("cov_elite", 0) == 1 and counts.get("cov_grunt", 0) == 3 and counts.get("cov_jackal", 0) == 2, "1 Elite + 3 Grunts + 2 Jackals (R1 C5 default B): %s" % str(counts))
	var started := 0
	for s in cov:
		for i in exits.size():
			if (s.brain.post if false else true):
				pass
		started += 1
	T.deploy("gauge_spirit", 0, exits)
	await Lib.seconds(self, d, 3.0)
	var cov2 := 0
	for s in d.soldiers:
		if s.team == "cov":
			cov2 += 1
	_check("DEPLOY", cov2 == 6, "a second call for the same Spirit and slot is ignored (still %d)" % cov2)
	_check("DEPLOY", d.stats.deploy_dupes >= 1 or control == "no_dupe_guard", "the duplicate was counted")
	_check("DEPLOY", d.stats.net_noop + d.stats.net_registered >= d.soldiers.size(), "every soldier registered with MergeNet or was counted as a no-op")
	var lead: Node = null
	for s in cov:
		if s.role == "leader":
			lead = s
	_check("DEPLOY", lead != null and lead.type_id == "cov_elite", "the Elite leads the squad")
	d.reset(1)


## ---- NET: a soldier's state crosses the wire and rebuilds the same soldier on the other side ---------------------------------
func _net(d: Node3D) -> void:
	d.reset(4)
	await Lib.frames(self, 3)
	var a: Node = d.spawn("cov_elite", "plasma_rifle", Vector3(-80.0, 0.05, -80.0), 1.0, "")
	a.brain = null
	a.global_position = Vector3(-77.5, 0.05, -70.25)
	a.rotation.y = 2.0
	a.hp = 63.0
	a.crouch = 0.4
	var st: Dictionary = a.net_state()
	var b: Node = d.spawn("cov_elite", "plasma_rifle", Vector3(-60.0, 0.05, -60.0), 0.0, "")
	b.net_proxy = true
	b.brain = null
	var st2: Dictionary = st.duplicate()
	if control == "drop_position":
		st2.erase("p")
	b.apply_net_state(st2)
	_check("NET", b.global_position.distance_to(a.global_position) < 0.01, "position survives the round trip (%.3f m off)" % b.global_position.distance_to(a.global_position))
	_check("NET", absf(b.rotation.y - a.rotation.y) < 0.001 and absf(b.hp - a.hp) < 0.001 and absf(b.crouch - a.crouch) < 0.001, "yaw, hp and stance survive")
	for k in ["p", "y", "hp", "al", "ty", "tm"]:
		_check("NET", st.has(k), "net_state carries '%s'" % k)
	a.global_position = Vector3(-30.0, 0.05, -30.0)     # the host's soldier moves away (the spacing rule would nudge two overlapping ones)
	var p0: Vector3 = b.global_position
	await Lib.frames(self, 30)
	_check("NET", b.global_position.distance_to(p0) < 0.001, "a client's mirror does not move on its own (CLIENTREADONLY for soldiers)")
	d.reset(1)
