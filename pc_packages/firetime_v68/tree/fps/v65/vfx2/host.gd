## V65 lane VFX2 (S-2026-11-25-V65): the host of the approved WFX-01 Phase 2 Stage 2 vehicle effect packages (res://wfx01/<id>/effect.tscn).
## Everything here is fiction (a video game): the packages are sprites, shaders and sounds; the sim (damage, hit points, the shell's flight) is never touched.
## One node per viewport ("Vfx2Host"), made on the first shot. It owns: the lazily instanced packages, the per-frame sampling of the 'cov' family (Wraith, Revenant,
## Ghost, Banshee, Seraph: begin_frame / sample_shot / end_frame), and the 'tank' family (Scorpion, Grizzly: release()) through a PROXY model (see _tank_inst).
## The sim fires and lands the shot; this only DRAWS it. A shot the game launches is drawn from its predicted landing (the same arc / ray the game steps), and the
## game's real landing moves the package's contact to where the shot truly hit (land()).  No Node of the sim is referenced; the vehicle / craft code calls in.
## Per-unit cost: the 'budget' block of data/v65/vfx2/vfx2.json (a live-shot cap per package, a residue cap); one begin/sample/end per package with live shots per frame.
extends Node3D

const L := preload("res://fps/v65/vfx2/loader.gd")
const TankReportV66 := preload("res://fps/v66/tankreport/loader.gd")   # J-100 TANKREPORT (tankreport_v66)
const FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FIRESND (firesnd_v68)

var clock := 0.0
var cov: Dictionary = {}        # package id -> effect node (shared by every shooter)
var shots: Array = []           # live 'cov' shots (handles)
var tank: Dictionary = {}       # shooter instance id -> {"fx", "root", "barrel", "muzzles", "susp", "id"}
var slot_i: Dictionary = {}     # package id -> next slot
var last_n: Dictionary = {}     # package id -> shots drawn last frame (a frame with none still clears)
var timelines: Dictionary = {}  # package id -> {"fire": [[key, gain]], "impact": [...], "master": f}
var ledger: Array = []          # gauge sensors: every shot the host started or landed {"id","kind","t"}
var stats := {"started": 0, "landed": 0, "cancelled": 0, "dropped": 0, "mismatch_m": 0.0, "cues": 0, "released": 0, "refused": 0}


# ---- switch and package lookup --------------------------------------------------------------------------------------------------------------------------

static func on() -> bool:
	return L.flag("vfx2_v65")


## A package whose scene is in the tree (a gauge control removes one on purpose). "" = fall back to V64's own effect.
static func package_scene(id: String) -> String:
	var row: Dictionary = (L.value("effects", {}) as Dictionary).get(id, {})
	if row.is_empty() and _cobra_ids().has(id):   # V66 COBRALOCK: a Phase 3 Stage 2 Cobra package (wfx01/<id>/effect.tscn, installed whole from its approved zip)
		row = {"scene": "res://wfx01/%s/effect.tscn" % id}
	if row.is_empty() or L.control() == "missing:" + id:
		return ""
	var p := String(row.get("scene", ""))
	return p if ResourceLoader.exists(p) else ""


## The package for a vehicle row id (scorpion, wraith, ghost ...), or "" (off, no row, package absent).
static func vehicle_effect(actor_id: String) -> String:
	if not on():
		return ""
	var row: Dictionary = (L.value("vehicles", {}) as Dictionary).get(actor_id, {})
	if row.is_empty():   # V66 COBRALOCK: a vehicle with a lockdown block draws its mobile gun with its Phase 3 package
		row = (load("res://fps/v66/cobralock/loader.gd").vehicle(actor_id).get("mobile", {}) as Dictionary)
	var id := String(row.get("effect", ""))
	return id if id != "" and package_scene(id) != "" else ""


## V66 COBRALOCK: the Phase 3 package ids the lockdown vehicles name (mobile and lock guns).
static func _cobra_ids() -> Dictionary:
	var out := {}
	var CL = load("res://fps/v66/cobralock/loader.gd")
	if not CL.on():
		return out
	for vid in (CL.value("vehicles", {}) as Dictionary).keys():
		var blk: Dictionary = CL.value("vehicles", {})[vid]
		for k in ["mobile", "lock"]:
			var e := String((blk.get(k, {}) as Dictionary).get("effect", ""))
			if e != "":
				out[e] = vid
	return out


static func craft_effect(actor_id: String) -> String:
	if not on():
		return ""
	var row: Dictionary = (L.value("craft", {}) as Dictionary).get(actor_id, {})
	var id := String(row.get("effect", ""))
	return id if id != "" and package_scene(id) != "" else ""


static func api_of(id: String) -> String:
	if not (L.value("effects", {}) as Dictionary).has(id) and _cobra_ids().has(id):
		return "u3"   # V66 COBRALOCK: the Phase 3 UNSC carrier API (bind_model / release(bore, end, normal, cam, dir, far, armour, serial)), as the WFXDES lane names it
	return String(((L.value("effects", {}) as Dictionary).get(id, {}) as Dictionary).get("api", "cov"))


static func host(ctx: Node) -> Node:
	var vp: Viewport = ctx.get_viewport()
	var h := vp.get_node_or_null("Vfx2Host")
	if h == null:
		h = (load("res://fps/v65/vfx2/host.gd") as GDScript).new()
		h.name = "Vfx2Host"
		vp.add_child(h)
	return h


static func _bud(k: String, d: float) -> float:
	return float((L.value("budget", {}) as Dictionary).get(k, d))


# ---- prediction (the same arc / ray the game steps; cosmetic only) ---------------------------------------------------------------------------------------

## A straight bolt: first hit along a ray, or the far end. ray = Callable(a, b) -> Dictionary (position, normal, collider) or {}.
static func predict_line(ray: Callable, a: Vector3, dir: Vector3, reach: float) -> Dictionary:
	var b := a + dir.normalized() * reach
	var h: Dictionary = ray.call(a, b)
	if h.is_empty():
		return {"hit": false, "pos": b, "normal": Vector3.UP, "dist": reach}
	return {"hit": true, "pos": h.position, "normal": h.normal, "dist": a.distance_to(h.position)}


## A shell on the game's own arc (gravity g, step dt, life s): first hit, or where it ends. Returns {"hit", "pos", "normal", "t"}.
static func predict_arc(ray: Callable, a: Vector3, v: Vector3, g: float, life: float) -> Dictionary:
	var dt := _bud("predict_dt", 0.04)
	var t := 0.0
	var p := a
	var vel := v
	while t < minf(life, _bud("max_predict_s", 10.0)):
		vel += Vector3.DOWN * g * dt
		var q := p + vel * dt
		t += dt
		var h: Dictionary = ray.call(p, q)
		if not h.is_empty():
			var f := clampf(p.distance_to(h.position) / maxf(p.distance_to(q), 0.000001), 0.0, 1.0)
			return {"hit": true, "pos": h.position, "normal": h.normal, "t": t - dt + dt * f}
		p = q
		if p.y < -60.0:
			break
	return {"hit": false, "pos": p, "normal": Vector3.UP, "t": t}


# ---- sound ----------------------------------------------------------------------------------------------------------------------------------------------

func _listener_gain(at: Vector3) -> float:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return 1.0
	var d := cam.global_position.distance_to(at)
	var r0 := _bud("sound_ref_m", 25.0)
	var r1 := _bud("sound_zero_m", 420.0)
	var k := clampf(1.0 - (d - r0) / maxf(r1 - r0, 1.0), 0.0, 1.0)
	return k * k


func _timeline(id: String) -> Dictionary:
	if timelines.has(id):
		return timelines[id]
	var out := {"fire": [], "impact": [], "master": 1.0}
	var f := FileAccess.open("res://wfx01/%s/audio/full_timeline.json" % id, FileAccess.READ)
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			out["master"] = float(d.get("master_gain", 1.0))
			var fire_start := -1
			var seen_impact := false
			for e in d.get("events", []):
				if int(e.get("chapter", 0)) != 0:
					continue
				var role := String(e.get("role", ""))
				if role == "impact" and not seen_impact:
					seen_impact = true
					(out["impact"] as Array).append([String(e.key), float(e.gain)])
				elif (role == "fire" or role == "approach") and not seen_impact and (fire_start < 0 or int(e.start) == fire_start):
					fire_start = int(e.start)
					(out["fire"] as Array).append([String(e.key), float(e.gain)])
	timelines[id] = out
	return out


func _cues(id: String, which: String, at: Vector3, gain := -1.0) -> int:   # V68 FARSHELL: gain >= 0 replaces the camera-distance gain
	if has_meta("wfxdes_silent"):   # V66 WFXWARM (wfxwarm_v66): a warm-up host draws, never sounds
		return 0
	var fx = cov.get(id)
	if fx == null:
		return 0
	var tl := _timeline(id)
	var g := _listener_gain(at) if gain < 0.0 else gain   # V68 FARSHELL
	var n := 0
	for c in tl[which]:
		fx.play_cue(String(c[0]), float(c[1]) * g, float(tl["master"]))
		n += 1
	stats["cues"] += n
	return n


# ---- the 'cov' family: Wraith, Revenant, Ghost, Banshee, Seraph --------------------------------------------------------------------------------------------

func _cov_fx(id: String) -> Node:
	if cov.has(id) and is_instance_valid(cov[id]):
		return cov[id]
	var path := package_scene(id)
	if path == "":
		return null
	var fx: Node = (load(path) as PackedScene).instantiate()
	var sub := String(((L.value("blast_scale", {}) as Dictionary).get(id, "")))
	if sub != "" and L.control() != "bigblast":   # Costa 24 Nov: the Banshee's and Seraph's main-gun blast SMALLER; the package hardcodes 0.60 in impact_scale(): a subclass in our own folder overrides it (package files untouched)
		fx.set_script(load(sub))
	fx.set("texture_density", 0)
	fx.set("fade_on", true)
	add_child(fx)
	cov[id] = fx
	return fx


## Start a shot of a 'cov' package. origin / fwd = the muzzle and the way the shot leaves (+Z of the package socket); end / normal = where it is predicted to land
## (hit false = it ends in the air: drawn in flight only); flight_s = predicted flight. Returns the handle (null = refused: the caller draws V64's effect).
func cov_shot(id: String, origin: Vector3, fwd: Vector3, end: Vector3, normal: Vector3, flight_s: float, hit: bool, ground: bool, landed_now := false, fire_gain := -1.0) -> Dictionary:   # V68 FARSHELL: fire_gain (-1 = the camera-distance gain)
	var fx := _cov_fx(id)
	if fx == null or fwd.length_squared() < 0.0001:
		stats["refused"] += 1
		return {}
	if L.control() == "offbarrel":   # gauge control: the package fires from 3 m above the barrel
		origin += Vector3.UP * 3.0
	var f := fwd.normalized()
	var up := Vector3.RIGHT if absf(f.dot(Vector3.UP)) > 0.98 else Vector3.UP
	var pose := Transform3D(Basis.looking_at(-f, up), origin)   # +Z of the socket along the shot, as the packages' own binding check wants (dot > 0.98)
	if L.control() == "reversed":
		pose = Transform3D(Basis.looking_at(f, up), origin)
	if not fx.validate_socket(pose, f):
		stats["refused"] += 1
		return {}
	var active := 0
	for s in shots:
		if s.id == id:
			active += 1
	if active >= int(_bud("max_active", 16.0)):
		for i in shots.size():
			if shots[i].id == id:
				shots.remove_at(i)
				stats["dropped"] += 1
				break
	var slot: int = int(slot_i.get(id, 0))
	slot_i[id] = (slot + 1) % 128
	var h := {"id": id, "origin": origin, "end": end, "t0": clock, "flight": maxf(flight_s, 0.05), "slot": slot, "contact": end, "normal": normal.normalized() if normal.length_squared() > 0.0001 else Vector3.UP,
		"ground": ground, "hit": hit, "landed": landed_now, "impact_cue": false, "dead": false, "used_muzzle": 0, "used_flight": 0, "used_impact": 0, "cues": 0, "pos": origin}
	h["cues"] = _cues(id, "fire", origin, fire_gain)   # V68 FARSHELL
	shots.append(h)
	stats["started"] += 1
	ledger.append({"id": id, "kind": "start", "t": clock})
	return h


## The game's real landing: the package's contact moves to where the shot truly hit, and its flight ends now.
func land(h: Dictionary, at: Vector3, normal: Vector3, ground: bool) -> void:
	if h.is_empty() or h.get("dead", true):
		return
	if h.get("kind", "cov") == "tank":
		stats["mismatch_m"] = maxf(float(stats["mismatch_m"]), (h.end as Vector3).distance_to(at))
		h["landed"] = true
		stats["landed"] += 1
		var sh = h.get("node")
		if sh != null and is_instance_valid(sh) and L.control() != "nolandmove":
			var d: Vector3 = at - (sh.point as Vector3)
			if d.length() > 0.25:   # the shell hit somewhere else than predicted (a moving target): everything the package times to the landing moves there (CHK-VFX2 B2)
				var t_imp := float(sh.travel) - 0.0001
				sh.point = at
				for e in sh.entries:
					if float(e.start) >= t_imp:
						if e.has("p"):
							e["p"] = (e.p as Vector3) + d
						if is_instance_valid(e.node) and e.node is Node3D and not (e.node is GPUParticles3D and false):
							(e.node as Node3D).global_position += d
				h["end"] = at
				h["moved_m"] = d.length()
				stats["moved"] = int(stats.get("moved", 0)) + 1
		return
	h["flight"] = maxf(clock - float(h.t0), 0.05)
	h["contact"] = at
	h["end"] = at
	h["normal"] = normal.normalized() if normal.length_squared() > 0.0001 else Vector3.UP
	h["ground"] = ground
	h["hit"] = true
	h["landed"] = true
	stats["landed"] += 1


func cancel(h: Dictionary) -> void:
	if not h.is_empty():
		h["dead"] = true
		stats["cancelled"] += 1


func _process(dt: float) -> void:
	clock += dt
	_tick_cov()


func _tick_cov() -> void:
	var cam := get_viewport().get_camera_3d()
	var residue := _bud("residue_s", 9.0)
	var by_id: Dictionary = {}
	for i in range(shots.size() - 1, -1, -1):
		var s: Dictionary = shots[i]
		var age := clock - float(s.t0)
		if s.dead or age > float(s.flight) + residue or (not s.hit and age > float(s.flight) + 0.5):
			shots.remove_at(i)
			continue
		if not by_id.has(s.id):
			by_id[s.id] = []
		(by_id[s.id] as Array).append(s)
	for id in last_n.keys():   # a package that had shots last frame and has none now still draws one empty frame (it hides its nodes at begin_frame)
		if not by_id.has(id):
			by_id[id] = []
	last_n.clear()
	for id in by_id.keys():
		var fx = cov.get(id)
		if fx == null or not is_instance_valid(fx):
			continue
		if cam == null:
			continue
		fx.begin_frame(cam, "game")
		for s in by_id[id]:
			var age := clock - float(s.t0)
			var fl: float = float(s.flight)
			if not s.landed and age >= fl:
				fl = age + 0.05   # the game's shell has not landed yet: the package waits for it (never an impact in the air)
			if not s.hit and age >= fl:
				continue   # a shot that ends in the air is drawn in flight only (no impact)
			var before := int(fx.get("used"))
			fx.sample_shot(s.origin, s.end, age, fl, s.slot, clock, s.contact, s.normal, s.ground)
			var used := int(fx.get("used")) - before
			if age < 0.12:
				s["used_muzzle"] += maxi(used, 0)
			if age < fl:
				s["used_flight"] += maxi(used, 0)
			elif s.hit:
				s["used_impact"] += maxi(used, 0)
			if s.hit and s.landed and not s.impact_cue and age >= fl:
				s["impact_cue"] = true
				s["cues"] += _cues(id, "impact", s.contact)
				ledger.append({"id": id, "kind": "impact", "t": clock})
		fx.end_frame()
		_cap_lamps(fx)
		last_n[id] = (by_id[id] as Array).size()
		if (by_id[id] as Array).is_empty():
			last_n.erase(id)


## The packages' contact glow is one OmniLight3D of up to ~46 m range at energy 4 (the Wraith's: span x 2.4): in a closed hangar, 10 m from the landing, it washes every
## wall pale lilac with a hard edge where its range ends (CHK-VFX2 B1). The package was approved in open Forward+ views; here its lamps are capped to the data's range and energy.
## Measured by tests/v65/vfx2/probe_render.gd --wall3d (A/B, control nolampcap). Presentation only.
func _cap_lamps(fx: Node) -> void:
	if L.control() == "nolampcap":
		return
	var rng := _bud("lamp_range_cap_m", 18.0)
	var en := _bud("lamp_energy_cap", 1.6)
	for l in (fx.get("lamps") as Array):
		if l is OmniLight3D and l.visible:
			l.omni_range = minf(l.omni_range, rng)
			l.light_energy = minf(l.light_energy, en)


# ---- the 'tank' family: Scorpion, Grizzly (release()) ------------------------------------------------------------------------------------------------------
## Today's N07 hulls do not carry the N21 R5 node set the package binds to (CHASSIS, RECOIL, SUSPENSION_1..4): the package is bound to a PROXY model of empty nodes that
## this host places on the real hull at every shot. The package's own recoil / hull-pitch pose moves only those empty nodes (nothing drawn); the drawn recoil stays V64's
## (data/v64/wfx.json, Costa's 24 Nov weight notes), so two things never move one mesh. The MUZZLE of the proxy is set to the real muzzle's pose.

func _tank_inst(veh: Node3D, id: String, muzzle_names: Array) -> Dictionary:
	var key := veh.get_instance_id()
	if tank.has(key) and is_instance_valid((tank[key] as Dictionary).get("fx")):
		return tank[key]
	var path := package_scene(id)
	if path == "":
		return {}
	var fx: Node = (load(path) as PackedScene).instantiate()
	fx.set("soft_particles", bool((L.value("tank", {}) as Dictionary).get("soft_particles", false)))
	add_child(fx)
	var root := Node3D.new()
	root.name = "Vfx2Proxy"
	add_child(root)
	var chassis := Node3D.new()
	chassis.name = "CHASSIS"
	root.add_child(chassis)
	var barrel := Node3D.new()
	barrel.name = "BARREL"
	root.add_child(barrel)
	var mz: Array = []
	var susp: Array = []
	for i in range(1, 5):
		var n := Node3D.new()
		n.name = "SUSPENSION_%d" % i
		root.add_child(n)
		susp.append(n)
	var cfg = load("res://wfx01/%s/recoil.tres" % id)   # the package's own node names (sockets, recoil_nodes): RECOIL / RECOIL_1 / RECOIL_2 ...
	var socks: PackedStringArray = cfg.sockets if cfg != null else PackedStringArray(muzzle_names)
	var recs: PackedStringArray = cfg.recoil_nodes if cfg != null else PackedStringArray(["RECOIL"])
	for i in socks.size():
		var rn := Node3D.new()
		rn.name = recs[mini(i, recs.size() - 1)]
		barrel.add_child(rn)
		var m := Node3D.new()
		m.name = socks[i]
		rn.add_child(m)
		mz.append(m)
	if not fx.bind_model(root):
		fx.queue_free()
		root.queue_free()
		return {}
	var inst := {"fx": fx, "root": root, "barrel": barrel, "muzzles": mz, "susp": susp, "id": id, "veh": veh, "gain": 1.0}
	tank[key] = inst
	if fx.has_signal("cue_started"):
		fx.cue_started.connect(func(_role: String, _bore: int, _el: float) -> void:
			if is_instance_valid(fx) and not (fx.get("voices") as Array).is_empty():
				var p = (fx.get("voices") as Array).back()
				if is_instance_valid(p):
					if has_meta("wfxdes_silent"):   # V66 WFXWARM (wfxwarm_v66): the warm-up host's voices are stopped and freed the way they end by themselves
						p.stop()
						p.finished.emit()
						return
					var g := float(inst["gain"])
					if (TankReportV66.on() or FireSndV68.on()) and _role.begins_with("impact"):   # V68 FIRESND: the impact by where it lands with firesnd on too   # J-100 TANKREPORT (tankreport_v66): the impact cue is heard from where the shell lands, not from the shooter
						g = _tr_impact_gain(fx, _bore, g)
					p.volume_db += linear_to_db(maxf(g, 0.0001))
					var lead := FireSndV68.fire_lead_s(veh, id, _role)   # V68 FIRETIME (firetime_v68): your own tank's barrel boom starts past its quiet lead-in (off: 0)
					if lead > 0.0:
						p.seek(lead)
					stats["cues"] += 1)
	return inst


## J-100 TANKREPORT: the gain of the impact cue just started for `bore`: the landed shot's own end point (tank_shot stamps it), heard from the camera now.
func _tr_impact_gain(fx, bore: int, fallback: float) -> float:
	if TankReportV66.control() == "muzzlegain":   # gauge red control: the old reading (the shooter's distance)
		return fallback
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return fallback
	for s in (fx.get("active_shots") as Array):
		var n = (s as Dictionary).get("node")
		if int(s.get("bore", -1)) == bore and bool(s.get("impact_played", false)) and is_instance_valid(n) and n.has_meta("tr_end") and not n.has_meta("tr_heard"):
			n.set_meta("tr_heard", true)
			TankReportV66.stats["impact_at_end"] += 1
			if n.has_meta("tr_from") and not FireSndV68.impact_by_land():   # V68 FIRESND: the explosion is heard from where it lands (skips tankvol_v67's pin to the shooter)   # V67S4e #112 (tankvol_v67): your own shot's impact is not quieter for a far target (off: the landing distance, as V67S4c)
				var own = load("res://fps/v67/s4fix/s4fix.gd").own_impact_gain(cam.global_position.distance_to(n.get_meta("tr_from")), fallback)
				if own >= 0.0:
					return own
			return TankReportV66.cue_gain(cam.global_position.distance_to(n.get_meta("tr_end")), _listener_gain(n.get_meta("tr_end")))
	return fallback


## Fire one bore of a tank package from the real hull. model_xf = the hull's drawn transform; barrel_pos = the real barrel pivot; muzzle_xf = the real muzzle (its +Z is the bore).
## end / normal = the predicted landing; flight_s = the game's own shell flight (the package's impact is retimed to it: its shell is a near-hitscan 600 m/s, the game's 110 m/s).
func tank_shot(veh: Node3D, id: String, muzzle_names: Array, bore: int, model_xf: Transform3D, barrel_pos: Vector3, suspension_pos: Array, muzzle_xf: Transform3D, dir: Vector3, end: Vector3, normal: Vector3, flight_s: float) -> Dictionary:
	var inst := _tank_inst(veh, id, muzzle_names)
	if inst.is_empty():
		stats["refused"] += 1
		return {}
	var fx = inst.fx
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		stats["refused"] += 1
		return {}
	(inst.root as Node3D).global_transform = model_xf.orthonormalized()
	(inst.barrel as Node3D).global_position = barrel_pos
	for i in mini(suspension_pos.size(), 4):
		((inst.susp as Array)[i] as Node3D).global_position = suspension_pos[i]
	var mzs: Array = inst.muzzles
	if L.control() == "offbarrel":   # gauge control
		muzzle_xf.origin += Vector3.UP * 3.0
	for i in mzs.size():
		(mzs[i] as Node3D).global_transform = muzzle_xf.orthonormalized()
	var d := dir.normalized()
	if L.control() == "reversed":
		(mzs[bore] as Node3D).global_transform = Transform3D(muzzle_xf.basis.orthonormalized().rotated(Vector3.UP, PI), muzzle_xf.origin)
	inst["gain"] = _listener_gain(muzzle_xf.origin)
	if TankReportV66.on():   # J-100 TANKREPORT (tankreport_v66): the fire cue falls gently with the shooter's distance (no hard zero at 420 m; never quieter than before)
		inst["gain"] = TankReportV66.cue_gain(cam.global_position.distance_to(muzzle_xf.origin), float(inst["gain"]))
	inst["gain"] = FireSndV68.cue_gain(veh, float(inst["gain"]))   # V68 FIRESND (firesnd_v68): your own fire cue at full gain, never a camera-distance gain (off: unchanged)
	var far := cam.global_position.distance_to(muzzle_xf.origin) > _bud("far_m", 160.0)
	var n0: int = (fx.get("active_shots") as Array).size()
	var ok: bool = fx.release(bore, end, normal if normal.length_squared() > 0.0001 else Vector3.UP, cam, d, far)
	if not ok or (fx.get("active_shots") as Array).size() <= n0:
		stats["refused"] += 1
		return {}
	stats["released"] += 1
	stats["started"] += 1
	var sh = ((fx.get("active_shots") as Array).back() as Dictionary).node
	if TankReportV66.on() or FireSndV68.on():   # V68 FIRESND: the landing point is stamped with firesnd on too   # J-100 TANKREPORT: the landing point for the impact cue's gain; the report always plays at the shooter (vehicle_v58 plays it itself only under vehreport_v66)
		sh.set_meta("tr_end", end)
		sh.set_meta("tr_from", muzzle_xf.origin)   # V67S4e #112 (tankvol_v67): where it was fired from
		if not load("res://fps/v66/seatprompt/seatprompt.gd").flag("vehreport_v66") and not has_meta("wfxdes_silent") and is_instance_valid(veh) and veh.has_method("_play_shot"):
			veh.call("_play_shot", muzzle_xf.origin)
			TankReportV66.stats["forced"] += 1
	load("res://fps/v66/wfxshare/share.gd").dedupe(sh)   # V66 WFXSHARE (wfxshare_v66): one GL program per shader code, not one per shot (the every-shot hitch)
	var delta := flight_s - float(sh.travel)
	if delta > 0.0:   # the shell flies as long as the game's flies; everything the package times to the landing waits for it
		var t_old := float(sh.travel)
		for e in sh.entries:
			if float(e.start) >= t_old - 0.0001:
				e["start"] = float(e.start) + delta
			elif String(e.kind) in ["streak", "wake"]:
				e["life"] = float(e.life) + delta
		sh.travel = t_old + delta
	ledger.append({"id": id, "kind": "start", "t": clock})
	return {"kind": "tank", "id": id, "fx": fx, "node": sh, "end": end, "dead": false, "landed": false, "t0": clock, "origin": muzzle_xf.origin}


# ---- V66 COBRALOCK: the Phase 3 'u3' carrier family (the SP42 Cobra's mobile twins and siege railgun) ---------------------------------------------------------
## A port of the WFXDES lane's u3_shot (Experiments/x_desertperf_wfx_2026-11-28, fps/v65/vfx2/host.gd): the package is bound to a PROXY of empty nodes named as its
## recoil resource names them (sockets, pivots, bore witnesses, body), placed on the real hull from the real model's nodes of the same names (the R5 Cobra carries
## them all). drive_recoil off: the drawn hull is the game's (its own brace clip; V64's jolt), so two things never move one mesh. The siege package insists on its
## deploy clip having reached the lock: the proxy's own AnimationPlayer holds a stand-in clip at deploy_lock_s (the real hull plays the real clip; a shot is only
## ever asked for once the vehicle is locked). One instance per vehicle and package. When the WFXDES lane folds, its u3 replaces this (same names, same calls).
var u3 := {}


func _u3_inst(veh: Node3D, id: String) -> Dictionary:
	var key := "%d:%s" % [veh.get_instance_id(), id]
	if u3.has(key) and is_instance_valid((u3[key] as Dictionary).get("fx")):
		return u3[key]
	var path := package_scene(id)
	if path == "":
		return {}
	var fx: Node = (load(path) as PackedScene).instantiate()
	fx.set("soft_particles", false)
	fx.set("drive_recoil", false)
	add_child(fx)
	var cfg = load("res://wfx01/%s/recoil.tres" % id)
	var v: Dictionary = cfg.get("values") if cfg != null and cfg.get("values") is Dictionary else {}
	var root := Node3D.new()
	root.name = "CobraLockProxy"
	add_child(root)
	var nodes := {}
	var names: Array = []
	for k in ["sockets", "pivots", "bore_witness"]:
		for nm in v.get(k, []):
			if not names.has(String(nm)):
				names.append(String(nm))
	if not bool(v.get("body_root", true)) and String(v.get("body_node", "")) != "" and not names.has(String(v.body_node)):
		names.append(String(v.body_node))
	for nm in names:
		var n := Node3D.new()
		n.name = nm
		root.add_child(n)
		nodes[nm] = n
	var clip := String(v.get("deploy_clip", ""))
	if clip != "":
		var ap := AnimationPlayer.new()
		ap.name = "AnimationPlayer"
		root.add_child(ap)
		var lib := AnimationLibrary.new()
		var an := Animation.new()
		an.length = float(v.get("deploy_lock_s", 3.0)) + 0.1
		lib.add_animation(clip, an)
		ap.add_animation_library("", lib)
		ap.play(clip)
		ap.seek(an.length, true)
		ap.pause()
	if not fx.bind_model(root):
		fx.queue_free()
		root.queue_free()
		stats["refused"] += 1
		return {}
	var inst := {"fx": fx, "root": root, "nodes": nodes, "v": v, "id": id, "veh": veh, "gain": 1.0, "serial": 0}
	u3[key] = inst
	if fx.has_signal("cue_started"):
		fx.cue_started.connect(func(_role: String, _serial: int, _el: float) -> void:
			if is_instance_valid(fx) and not (fx.get("voices") as Array).is_empty():
				var p = (fx.get("voices") as Array).back()
				if is_instance_valid(p):
					if has_meta("wfxdes_silent"):   # a warm-up host draws, never sounds
						p.stop()
						p.finished.emit()
						return
					p.volume_db += linear_to_db(maxf(float(inst["gain"]), 0.0001))
					stats["cues"] += 1)
	return inst


## The proxy onto the real hull now (each shot, and each drawn frame while a charge glows at the muzzle).
func _u3_place(inst: Dictionary, veh: Node3D, xf: Transform3D) -> void:
	var astra: Node3D = veh.get("astra")
	var socks: Array = (inst.v as Dictionary).get("sockets", [])
	(inst.root as Node3D).global_transform = astra.global_transform.orthonormalized() if astra != null else veh.global_transform
	for nm in (inst.nodes as Dictionary).keys():
		var real: Node3D = astra.find_child(String(nm), true, false) as Node3D if astra != null else null
		var px: Node3D = inst.nodes[nm]
		if real != null:
			px.global_transform = real.global_transform.orthonormalized()
		elif socks.has(nm):
			px.global_transform = xf.orthonormalized()
		else:
			px.global_transform = Transform3D(xf.basis.orthonormalized(), xf.origin - xf.basis.z.normalized() * 1.0)


func u3_sync(veh: Node3D, id: String) -> void:
	var key := "%d:%s" % [veh.get_instance_id(), id]
	if not u3.has(key):
		return
	var inst: Dictionary = u3[key]
	if is_instance_valid(inst.get("fx")):
		_u3_place(inst, veh, veh.global_transform)


## The siege package's muzzle charge (README: begin_sequence(0.90) before the release).
func u3_charge(veh: Node3D, id: String, lead_s: float) -> void:
	var inst := _u3_inst(veh, id)
	if inst.is_empty():
		return
	_u3_place(inst, veh, veh.global_transform)
	inst.fx.begin_sequence(lead_s)


## Fire one shot of a Phase 3 carrier from the real hull. xf = the game's fired muzzle; dir = the shell's launch; end / normal = the predicted landing; flight_s =
## the game's own flight (the package's travel is retimed to it); bore = the package's socket index (-1: its serial order). Returns the handle the vehicle's land() /
## cancel() takes ({} = refused: V64 draws it).
func u3_shot(veh: Node3D, id: String, xf: Transform3D, dir: Vector3, end: Vector3, normal: Vector3, flight_s: float, bore := -1, armour := false) -> Dictionary:
	var inst := _u3_inst(veh, id)
	if inst.is_empty():
		stats["refused"] += 1
		return {}
	var fx = inst.fx
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		stats["refused"] += 1
		return {}
	var v: Dictionary = inst.v
	var socks: Array = v.get("sockets", [])
	var b: int = (bore if bore >= 0 else int(inst.serial)) % maxi(socks.size(), 1)
	_u3_place(inst, veh, xf)
	var sock_xf: Transform3D = (inst.nodes[String(socks[b])] as Node3D).global_transform if socks.size() > 0 else xf
	var d := dir.normalized()
	if d.dot(sock_xf.basis.z.normalized()) <= 0.86:   # the game's shell leaves from its own muzzle: draw the package along the bore of its own socket
		d = sock_xf.basis.z.normalized()
	inst["gain"] = _listener_gain(sock_xf.origin)
	var far := cam.global_position.distance_to(sock_xf.origin) > _bud("far_m", 160.0)
	var n0: int = (fx.get("active_shots") as Array).size()
	var ok: bool = fx.release(b, end, normal if normal.length_squared() > 0.0001 else Vector3.UP, cam, d, far, armour, int(inst.serial))
	if not ok or (fx.get("active_shots") as Array).size() <= n0:
		stats["refused"] += 1
		return {}
	if armour:
		stats["armour"] = int(stats.get("armour", 0)) + 1
	inst["serial"] = int(inst.serial) + 1
	stats["released"] += 1
	stats["started"] += 1
	var item: Dictionary = (fx.get("active_shots") as Array).back()
	var sh = item.node
	load("res://fps/v66/wfxshare/share.gd").dedupe(sh)   # V66 WFXSHARE: one GL program per shader code (the every-shot hitch)
	_u3_trim_back(sh, sock_xf)
	var delta := flight_s - float(sh.travel)
	if delta > 0.0:   # the drawn round flies as long as the game's; everything timed to the landing waits for it
		var t_old := float(sh.travel)
		for e in sh.entries:
			if float(e.start) >= t_old - 0.0001:
				e["start"] = float(e.start) + delta
			elif String(e.kind) in ["streak", "wake", "rail", "ion", "flight_rim", "body"]:
				e["life"] = float(e.life) + delta
		sh.travel = t_old + delta
		item["limit"] = float(item.limit) + delta
	ledger.append({"id": id, "kind": "start", "t": clock})
	return {"kind": "tank", "id": id, "fx": fx, "node": sh, "end": end, "dead": false, "landed": false, "t0": clock, "origin": sock_xf.origin}


## V66 COBRALOCK: the siege package's ion sleeves are cylinders sized by the shot's length (each 11.6 % of it, the first centred 3 % out), so the first
## one reaches back 2.8 % of the range BEHIND the muzzle: hidden in the hull at the approved film's range, but 18-28 m back at the game's 640-1,000 m,
## straight through the seated player's camera (measured 28 Nov: a flat blue band from the turret to the bottom of the screen). Here every sleeve that
## would start behind the muzzle is cut to start 0.3 m in front of it (same radius, colour, timing, the rest of its length). Package files untouched.
func _u3_trim_back(sh: Node, sock_xf: Transform3D) -> void:
	if load("res://fps/v66/cobralock/loader.gd").control() == "notrim":
		return
	var axis: Vector3 = sock_xf.basis.z.normalized()
	var o: Vector3 = sock_xf.origin
	for e in sh.entries:
		if String(e.kind) != "ion" or not is_instance_valid(e.node) or not (e.node as MeshInstance3D).mesh is CylinderMesh:
			continue
		var n := e.node as MeshInstance3D
		var cm := n.mesh as CylinderMesh
		var c: float = (n.global_position - o).dot(axis)
		var back: float = c - cm.height * 0.5
		if back >= 0.3:
			continue
		var cut: float = 0.3 - back
		if cm.height - cut < 0.5:
			e["life"] = 0.0
			n.hide()
			continue
		cm.height = cm.height - cut
		n.global_position += axis * cut * 0.5
		if e.has("p"):
			e["p"] = n.global_position
		stats["ion_trims"] = int(stats.get("ion_trims", 0)) + 1
