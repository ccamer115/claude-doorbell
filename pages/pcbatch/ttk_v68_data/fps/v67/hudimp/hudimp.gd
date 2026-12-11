## V67 HUDIMP (hud_impeccable_v67, Claude2 HUD lane, 2 Dec 2026): Costa's LOCKED first-person HUD "Impeccable" (2 Dec 12:37Z: round 3 for on foot,
## ADS, Bull and Crossbow; round 2 for the killed views; never round 4). Spec: HUD_FINAL/LOCKED_HUD_IMPECCABLE.md + CLAUDE2_PATCH_BRIEF.md.
## One instrument system, fixed footprints in every state: compass tape top centre, health / hull bar under it, hex radar bottom left, weapon panel
## bottom right, kill feed left (3 lines, 100 / 66 / 33 %), controls collapsed behind [H]. Amber is the one signal colour; hostile red #ff6b5c only.
## How it is built (brief item 6, "one CanvasLayer, no per-frame node churn"): it adds NO node. The V64 feel layer's HUD Control (FeelDirector, layer 30,
## one per game) hands its _draw to Draw.frame() (hudimp_draw.gd), which paints the whole HUD into that one canvas item; the V58 plate, the old minimap,
## the hold strip, the arms label and the old Labels are faded to alpha 0 (the canvas renderer skips them); the V58 aim point's own reticle is not drawn.
## Data (brief item 3): only real game values. Elements the stills invented that the game lacks are dropped, never faked: tank shell count 18 / 40,
## GEAR, "BAY 01 EXIT", "[SPACE] DEPLOY NOW" (the death camera has no skip). ALT is the craft's real height over the ground (one ray), CHARGE is the
## craft's real boost charge, the redeploy count is the death camera's real time left (deathcam_v66), speeds are the hull's real m/s.
## #74 / #81 (vehicle-playtest lane, hudcentre_v66): with this switch on, hudcentre_v66 is on too (REACH_HUDCENTRE_V66=off still wins), and the HUD draws
## ONE reticle: at the vehicle HUD's own aim mark when a seat has one (the V58 aim point / plate cross that hudcentre puts on the screen centre), else
## at the screen centre.
## Switch: data/v67/hud_impeccable.json flags.hud_impeccable_v67 (OFF), env REACH_HUD_IMPECCABLE_V67=on|off overrides. Off = every hook returns at once.
## Put-back (test_old_model PUTBACK row): force_v66() = off, reset() = read the file again. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v67/hud_impeccable.json"

static var _data = null
static var _flag = null
## tests only: a named defect the gates must catch ("" = none): "tworet" draws a second reticle 120 px right of the first (#74 Bighorn look);
## "fake" shows the stills' invented GEAR N / 18 / 40 values.
static var control := ""
## gauge reads (the probe and the unit test): what the last frame drew
static var stats := {"frames": 0, "last_frame": -1, "state": "", "reticles": 0, "reticle_pos": [], "texts": [], "rects": {}, "min_px": 999,
	"aim_skipped": 0, "plate_skipped": 0, "feel_taken": 0, "hidden": 0, "aim_toast": 0}

static var _toast_src := ""
static var _toast_text := ""
static var _toast_t0 := -99.0
static var _aim_toast := ""
static var _aim_toast_ms := -99999
static var _help_open := false
static var _h_down := false
static var _details := ""
static var _reload_max := {}   ## vehicle instance id -> the longest fire_cd seen (its real reload, measured in play)


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_HUD_IMPECCABLE_V67").strip_edges().to_lower()
		if env == "on" or env == "off":
			_flag = env == "on"
		else:
			_flag = bool((data().get("flags", {}) as Dictionary).get("hud_impeccable_v67", false))
	return bool(_flag)


static func value(key: String, fallback):
	return (data().get("values", {}) as Dictionary).get(key, fallback)


## test_old_model PUTBACK: the HUD before V67 (switch off). reset(): read the file and the env again.
static func force_v66() -> void:
	_flag = false


static func reset() -> void:
	_flag = null
	_data = null


## probe only: the A/B arm in one run (draw-call compare)
static func set_live(v: bool) -> void:
	_flag = v


## ---------------------------------------------------------------- hooks (each marked V67 HUDIMP where the patcher put it)

## fps/v64/feel/feel_hud.gd _draw(), first line: the feel layer's one canvas item draws the Impeccable HUD instead of its own body.
static func take_feel_draw(h) -> bool:
	if not on() or h == null:
		return false
	stats.feel_taken = int(stats.feel_taken) + 1
	load("res://fps/v67/hudimp/hudimp_draw.gd").frame(h)
	# kept from the feel layer, drawn as before (approved features the stills do not show): the enemy health bar over the head (CLAUDE1 #51),
	# the medal / +100 pop, the V65 HUD2 notices
	var dir = h.get("dir")
	var g = dir.get("game") if dir != null else null
	if dir != null and dir.get("prof") != null and g != null and is_instance_valid(g) and not bool(g.get("paused")):
		h.call("_draw_enemy_bar", dir.prof)
		h.call("_draw_rewards", dir.prof, (h as Control).size * 0.5)
		load("res://fps/v65/hud2/draw.gd").notices_draw(h, (h as Control).size)
	if h.get("_pending_mark") != null and int(h.get("_pending_mark")) >= 0:   # the base _draw's measurement row (marker latency), kept
		(h.get("marker_rows") as Array).append([int(h.get("_pending_mark")), Engine.get_process_frames(), String(h.get("_pending_kind"))])
		h.set("_pending_mark", -1)
	return true


## fps/ui/hud_theme_v58.gd _draw(), first line: the V58 plate draws nothing (its fields are still synced: hudc reads cross_on / cross_pos)
static func skip_plate() -> bool:
	if not on():
		return false
	stats.plate_skipped = int(stats.plate_skipped) + 1
	return true


## fps/ui/aim_v58.gd _draw(), the aim point block: the V58 aim point's ring is not drawn (its position is the one Impeccable reticle; lock bracket,
## lead circles and the toast are still drawn by aim_v58)
static func skip_aim_reticle() -> bool:
	if not on():
		return false
	stats.aim_skipped = int(stats.aim_skipped) + 1
	return true


## fps/ui/aim_v58.gd _draw(), the toast block (pkg_3 H7; MP4 review 3 Dec: aim_v58's boxed toast, e.g. bfcam's "V · first / third person" on boarding,
## sat over the seat toast and the HULL bar): the Impeccable toast shows it as its second line instead. Test control "aimtoast" = the old box (red).
static func take_aim_toast(text: String) -> bool:
	if not on() or control == "aimtoast":
		return false
	_aim_toast = text
	_aim_toast_ms = Time.get_ticks_msec()
	stats.aim_toast = int(stats.aim_toast) + 1
	return true


## fps/ui/hud.gd update(), last line: fade the old HUD nodes (alpha 0: the canvas renderer skips them) and keep the key text for [H] CONTROLS.
## With the switch off it puts back any alpha it took (the probe's live A/B).
static func hide_old(ui, details: String) -> void:
	_details = details
	if ui == null or not is_instance_valid(ui):
		return
	var hide := on()
	for key in ["hud", "prompt", "message", "cross", "health_bar", "title_label", "subtitle_label"]:
		var n = ui.get(key)
		if n is CanvasItem and is_instance_valid(n):
			_alpha(n, hide)
	var mm = ui.get("minimap")
	if mm is CanvasItem and is_instance_valid(mm):
		_alpha(mm, hide and not bool(mm.get("expanded")))   # M (the full map) still opens the old map
		var strip = (mm as Node).get_parent().get_node_or_null("HoldPointHudV58") if (mm as Node).get_parent() != null else null
		if strip is CanvasItem:
			_alpha(strip, hide)
	var g = ui.get("game")
	var r = g.get("rifle") if g != null and is_instance_valid(g) else null
	var arms = r.get("arms") if r != null and is_instance_valid(r) else null
	if arms != null and is_instance_valid(arms) and arms.get("label") is CanvasItem:
		_alpha(arms.label, hide)


static func _alpha(n: CanvasItem, hide: bool) -> void:
	if hide:
		if not n.has_meta("hudimp_a"):
			n.set_meta("hudimp_a", n.modulate.a)
			stats.hidden = int(stats.hidden) + 1
		n.modulate.a = 0.0
	elif n.has_meta("hudimp_a"):
		n.modulate.a = float(n.get_meta("hudimp_a"))
		n.remove_meta("hudimp_a")


## ---------------------------------------------------------------- names (brief item 7: new names only; Amalgam, never Covenant)

static func nm(s: String) -> String:
	var out: String = load("res://fps/v66/names/names.gd").t(s)
	return out.replace("COVENANT", "AMALGAM").replace("Covenant", "Amalgam").replace("covenant", "amalgam")


static func nm_short(s: String) -> String:
	var out: String = load("res://fps/v66/names/names.gd").ts(s)
	return out.replace("COVENANT", "AMALGAM").replace("Covenant", "Amalgam").replace("covenant", "amalgam")


## ---------------------------------------------------------------- the state (real values only; {} / -1 = the element is not drawn)

static func state(h) -> Dictionary:
	var dir = h.get("dir")
	var g = dir.get("game") if dir != null else null
	var vp: Vector2 = (h as Control).size
	var t := float(h.get("_t")) if h.get("_t") != null else 0.0
	var st := {"vp": vp, "t": t, "paused": false, "mode": "foot", "health": -1.0, "shield_f": -1.0, "hull": -1.0, "bar_label": "ON FOOT",
		"bearing": 0.0, "obj": {}, "points": {}, "feed": [], "dmg": [], "edge": [], "radar": [], "radar_obj": null, "weapon": {}, "vehicle": {},
		"vweapon": {}, "lock": {}, "reticle": {"show": false, "pos": vp * 0.5, "red": false, "fine": false}, "killed": {}, "toast": {}, "prompt": "",
		"help": false, "help_text": "", "exit": "", "control": control}
	if g == null or not is_instance_valid(g):
		return st
	st.paused = bool(g.get("paused"))
	var pos = g.get("possession")
	var mode := String(pos.mode) if pos != null else "ON_FOOT"
	var seat = pos.get("seat") if pos != null else null
	var cam: Camera3D = (h as Control).get_viewport().get_camera_3d()
	# ---- heading (north = -Z, the minimap's convention: GUESS until checked against the map's N)
	if cam != null and is_instance_valid(cam):
		var f := -cam.global_basis.z
		if Vector2(f.x, f.z).length() > 0.01:
			st.bearing = fposmod(rad_to_deg(atan2(f.x, -f.z)), 360.0)
	# ---- the state
	var killed: bool = load("res://fps/v66/c1/deathcam.gd").running(g)
	var rifle = dir.get("rifle") if dir.get("rifle") != null else g.get("rifle")
	if killed:
		st.mode = "killed"
		var dc = g.get_node_or_null("C1DeathCam")
		st.killed = {"left": int(ceilf(maxf(0.0, float(dc.get("left"))))) if dc != null and dc.get("left") != null else -1}
	elif mode in ["ROVER", "DROPSHIP", "TURRET"] and seat != null and is_instance_valid(seat):
		st.mode = "vehicle"
	elif mode == "ON_FOOT" and rifle != null and is_instance_valid(rifle) and float(rifle.get("aim_blend")) > float(value("ads_blend", 0.6)):
		st.mode = "ads"
	# ---- health / hull
	if st.mode == "vehicle":
		st.bar_label = "HULL"
		st.hull = _hull(g, seat, mode)
	else:
		st.health = clampf(float(dir.health()) if dir.has_method("health") else float(g.vitals.health), 0.0, 100.0)
		if st.mode == "killed":
			st.health = 0.0
			st.bar_label = "KILLED"
		elif st.mode == "ads":
			st.bar_label = "HEALTH"
		if float(dir.get("p_shield_max")) > 0.0 and st.mode != "killed":
			st.shield_f = clampf(float(dir.get("p_shield")) / float(dir.get("p_shield_max")), 0.0, 1.0)
	# ---- objective
	st.obj = _objective(g, cam)
	# ---- points
	if g.get("points_v58") != null:
		var ps: Dictionary = load("res://fps/points/points.gd").hud_state()
		if bool(ps.get("on", false)):
			st.points = {"points": int(ps.get("points", 0)), "key": String(ps.get("key", "B")), "shop": bool(ps.get("shop", false))}
	# ---- kill feed (the feel layer's rows, newest first)
	var rows: Array = h.get("feed_rows") if h.get("feed_rows") is Array else []
	var kf: Dictionary = load("res://fps/v64/feel/loader.gd").value("kill_feed", {})
	var hold := float(kf.get("hold_s", 3.0))
	var fade := float(kf.get("fade_s", 0.5))
	var n := 0
	for i in range(rows.size() - 1, -1, -1):
		if n >= int(value("feed_lines", 3)):
			break
		var row: Dictionary = rows[i]
		var age := t - float(row.get("t", t))
		var a := 1.0 if age <= hold else clampf(1.0 - (age - hold) / maxf(0.01, fade), 0.0, 1.0)
		st.feed.append({"a": nm(String(row.get("a", ""))).to_upper(), "at": String(row.get("at", "")), "b": nm(String(row.get("b", ""))).to_upper(), "bt": String(row.get("bt", "")), "alpha": a * [1.0, 0.66, 0.33][n]})
		n += 1
	# ---- damage arc + edge glow (the feel layer's hits)
	var dm: Array = h.get("dmg") if h.get("dmg") is Array else []
	for e in dm:
		var age2 := t - float(e.t)
		if age2 > 1.2:
			continue
		var ang := float(h.call("_screen_dir", e.from)) if h.has_method("_screen_dir") else 0.0
		st.dmg.append({"ang": ang, "a": clampf(1.0 - age2 / 1.2, 0.0, 1.0)})
		if age2 <= 0.9:
			st.edge.append({"side": Vector2(sin(ang), -cos(ang)), "a": clampf(1.0 - age2 / 0.9, 0.0, 1.0)})
	# ---- radar
	_radar(h, g, cam, st)
	# ---- weapon (on foot / ADS / killed)
	if st.mode != "vehicle" and rifle != null and is_instance_valid(rifle):
		st.weapon = _weapon(rifle)
	# ---- vehicle
	if st.mode == "vehicle":
		_vehicle(g, seat, mode, st)
	# ---- reticle (ONE: #81)
	var scoped: bool = rifle != null and is_instance_valid(rifle) and st.mode == "ads" and rifle.get("ads") != null and rifle.ads != null and rifle.ads.has_method("scoped") and bool(rifle.ads.scoped()) and float(rifle.get("aim_blend")) > 0.9
	var rpos: Vector2 = vp * 0.5
	if st.mode == "vehicle":
		var mk: Dictionary = load("res://fps/v66/hudc/hudc.gd").vehicle_mark(g)
		if not mk.is_empty():
			rpos = (h as Control).get_global_transform().affine_inverse() * (mk.pos as Vector2)
	st.reticle = {"show": not st.paused and not scoped, "pos": rpos, "red": bool(h.get("in_range_red")), "fine": st.mode == "ads"}
	# ---- the toast (brief item 4: the seat message fades after ~3 s)
	var m = pos.get("message") if pos != null else null   # NULLSAFE-3: KPoss has no message
	var msg := str(m) if m != null else ""
	var arms = rifle.get("arms") if rifle != null and is_instance_valid(rifle) else null
	if arms != null and is_instance_valid(arms) and float(arms.get("message_left")) > 0.0 and String(arms.get("message")) != "":
		msg = String(arms.get("message"))
	if msg != _toast_src:
		_toast_src = msg
		_toast_text = nm(msg)
		_toast_t0 = t
	var ts := float(value("toast_s", 3.0))
	var ta := 1.0 if t - _toast_t0 <= ts else clampf(1.0 - (t - _toast_t0 - ts) / 0.5, 0.0, 1.0)
	var aim_t := nm(_aim_toast) if Time.get_ticks_msec() - _aim_toast_ms <= 150 else ""   # aim_v58 asks for it every frame while its toast runs
	if st.mode != "ads":
		if _toast_text != "" and ta > 0.0:
			st.toast = {"text": _toast_text, "a": ta, "sub": aim_t}
		elif aim_t != "":
			st.toast = {"text": aim_t, "a": 1.0, "sub": ""}
	# ---- the on-foot prompt (the seat line is the V66 seat prompt's, kept as it is)
	if st.mode == "foot":
		var ui = g.get("ui")
		var plate = ui.get("plate") if ui != null else null
		st.prompt = nm(String(plate.get("prompt"))) if plate != null else (nm(String(ui.prompt.text)) if ui != null and ui.get("prompt") != null else "")
	# ---- [H] CONTROLS
	var hd: bool = Input.is_physical_key_pressed(KEY_H) and not bool(st.paused)
	if hd and not _h_down:
		_help_open = not _help_open
	_h_down = hd
	st.help = _help_open and st.mode != "ads"
	st.help_text = nm(_details)
	return st


static func _hull(g, seat, mode: String) -> float:
	if mode == "ROVER":
		var VD = load("res://fps/v58/vehdmg_v58.gd")
		if VD.on() and VD.is_vehicle(seat):
			return clampf(float(VD.hp(seat)) / maxf(1.0, float(VD.max_hp(seat))), 0.0, 1.0)
		return -1.0   # no vehicle damage in this build: no hull bar (never a fake 100)
	if mode == "DROPSHIP":
		var AD = load("res://fps/v66/crash/airdmg.gd")
		if AD.on() and AD.is_craft(seat):
			var s: Dictionary = AD.st(seat)
			return clampf(float(s.hp) / maxf(1.0, float(s.max)), 0.0, 1.0)
		if seat.get("hull_hp") != null:
			return clampf(float(seat.hull_hp) / 100.0, 0.0, 1.0)
	return -1.0


static func _objective(g, cam: Camera3D) -> Dictionary:
	var Obj = load("res://fps/v58/objective_v58.gd")
	var p := Vector3.INF
	var label := ""
	var d = g.get("soldiers")
	if Obj.shown_in(g):
		p = Obj.point()
		label = String(Obj.label_for(d))
	elif load("res://fps/v59/mapb/loader.gd").objectives_on() and Obj.is_spirit(g) and d != null and is_instance_valid(d):
		var M = load("res://fps/v59/mapb/objectives.gd")
		var sta: Dictionary = M.state(d)
		if bool(sta.get("built", false)):
			var me: Vector3 = cam.global_position if cam != null else Vector3.ZERO
			var bd := 1.0e12
			for id in sta.order:
				var o: Dictionary = sta.objs[id]
				if bool(o.destroyed):
					continue
				var dd := Vector2(o.pos.x - me.x, o.pos.z - me.z).length()
				if dd < bd:
					bd = dd
					p = o.pos
					label = String(o.label)
	if not p.is_finite() or cam == null:
		return {}
	var me2: Vector3 = cam.global_position
	var to := Vector2(p.x - me2.x, p.z - me2.z)
	return {"name": nm_short(label).to_upper(), "dist": to.length(), "bearing": fposmod(rad_to_deg(atan2(to.x, -to.y)), 360.0), "world": p}


static func _radar(h, g, cam: Camera3D, st: Dictionary) -> void:
	if cam == null or not is_instance_valid(cam):
		return
	var f := -cam.global_basis.z
	var fwd2 := Vector2(f.x, f.z)
	fwd2 = fwd2.normalized() if fwd2.length() > 0.01 else Vector2(0, -1)
	var right2 := Vector2(-fwd2.y, fwd2.x)
	var me := Vector2(cam.global_position.x, cam.global_position.z)
	var R = load("res://fps/v64/radar/radar.gd")
	if R.active(h):
		var r = R.of(h)
		var riders = load("res://fps/v66/c1/radarriders.gd")
		for bl in (r.get("blips") if r.get("blips") is Array else []):
			var rel: Vector2 = (riders.live_pos(r, bl) as Vector2) - me
			st.radar.append({"kind": String(bl.kind), "p": Vector2(rel.dot(right2), rel.dot(fwd2)), "a": float(bl.get("a", 1.0)) if bl is Dictionary else 1.0})
	else:
		for b in (h.get("radar_blips") if h.get("radar_blips") is Array else []):
			st.radar.append({"kind": String(b[0]), "p": b[1] as Vector2, "a": float(b[2]) if String(b[0]) == "seen" else 1.0})
	if not (st.obj as Dictionary).is_empty():
		var w: Vector3 = st.obj.world
		var rel2 := Vector2(w.x, w.z) - me
		st.radar_obj = Vector2(rel2.dot(right2), rel2.dot(fwd2))
	st.north = Vector2(Vector2(0, -1).dot(right2), Vector2(0, -1).dot(fwd2))


static func _weapon(rifle) -> Dictionary:
	var w := {"name": "", "slots": [], "ammo": int(rifle.get("ammo")), "reserve": int(rifle.get("reserve")), "note": "", "gren": {}, "gsel": ""}
	var wid := String(rifle.get("wid")) if rifle.get("wid") != null else "assault_rifle"
	w.name = wid.replace("_", " ").to_upper()
	if rifle.has_method("hud_note"):
		w.note = nm(String(rifle.hud_note())).to_upper()
	var arms = rifle.get("arms")
	if arms != null and is_instance_valid(arms):
		if arms.has_method("gun_on") and bool(arms.gun_on()):
			var slots: Array = arms.get("slots") if arms.get("slots") is Array else []
			for i in slots.size():
				if (slots[i] as Dictionary).is_empty():
					continue
				var sn := String((arms.spec_of(String(slots[i]["id"])) as Dictionary).get("name", slots[i]["id"]))
				w.slots.append({"key": str(i + 1), "name": nm(sn).to_upper(), "held": i == int(arms.get("held"))})
				if i == int(arms.get("held")):
					w.name = nm(sn).to_upper()
		if load("res://fps/v58/loader.gd").flag("grenades_v58") and arms.get("grenades") is Dictionary and not (arms.grenades as Dictionary).is_empty():
			w.gren = {"frag": int(arms.grenades.get("frag", 0)), "plasma": int(arms.grenades.get("plasma", 0))}
			w.gsel = String(arms.get("gsel"))
	return w


static func _vehicle(g, seat, mode: String, st: Dictionary) -> void:
	var vname := String(seat.get("display_name")) if seat.get("display_name") != null else String(seat.name)
	if vname.contains(" / "):
		vname = vname.substr(0, vname.find(" / "))
	var v := {"name": nm(vname.strip_edges()).to_upper(), "klass": "", "role": "", "speed": -1.0, "alt": -1.0, "charge": -1.0, "chip": ""}
	if mode == "ROVER":
		v.role = str(seat.get("role")).to_upper() if seat.get("role") != null else "DRIVER"
		var hog = seat.get("hog")
		if hog != null and is_instance_valid(hog) and str(hog.get("role")) in ["gunner", "passenger"]:
			v.role = str(hog.role).to_upper()
		v.klass = str(seat.get("vtype")).to_upper() if seat.get("vtype") != null else ""
		var lv = seat.get("linear_velocity")
		v.speed = (lv as Vector3).length() if lv is Vector3 else -1.0
		if str(seat.get("role")) == "driver" and seat.get("guns") is Dictionary and not (seat.guns as Dictionary).is_empty():
			var id := (seat as Object).get_instance_id()
			var cd := maxf(0.0, float(seat.get("fire_cd")))
			_reload_max[id] = maxf(float(_reload_max.get(id, 0.0)), cd)
			var mx := float(_reload_max[id])
			st.vweapon = {"name": "MAIN GUN" if seat.get("turret_node") != null else nm(String((seat.guns as Dictionary).get("name", "GUNS"))).to_upper(),
				"ready_f": (1.0 - cd / mx) if mx > 0.05 else 1.0, "count": -1, "state": "READY" if cd <= 0.0 else "RELOAD %.1f s" % cd}
	elif mode == "DROPSHIP":
		v.role = "PILOT"
		v.klass = String(seat.hud_title()).to_upper() if seat.has_method("hud_title") else ""
		v.speed = float(seat.get("real_speed")) if seat.get("real_speed") != null else ((seat.get("velocity") as Vector3).length() if seat.get("velocity") is Vector3 else -1.0)
		var q := PhysicsRayQueryParameters3D.create((seat as Node3D).global_position, (seat as Node3D).global_position + Vector3.DOWN * 3000.0, 1, [(seat as CollisionObject3D).get_rid()])
		var hit := (seat as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			v.alt = (seat as Node3D).global_position.y - float((hit.position as Vector3).y)
		var tun = seat.get("tuning")
		if tun != null and bool(tun.get("boostEnabled")):
			v.charge = clampf(float(seat.get("boost_charge")), 0.0, 1.0)
		v.chip = "HOVER · VTOL" if seat.has_method("plane_mode") and not bool(seat.plane_mode()) else "FLIGHT · " + String(seat.get("flight_state")).to_upper()
		var a = g.get("aim_v58")
		if a != null and is_instance_valid(a) and a.get("ui") != null and is_instance_valid(a.ui) and a.ui.get("plan") is Dictionary:
			var plan: Dictionary = a.ui.plan
			if String(plan.get("gun", "")) != "":
				st.vweapon = {"name": nm(String(plan.gun)).to_upper(), "ready_f": -1.0, "count": -1, "state": ""}
				var lk = plan.get("lock")
				st.lock = {"locked": lk != null, "text": ("LOCKED · %s · %s" % [nm(String(lk.name)).to_upper(), String(lk.text)]) if lk != null else "NO LOCK"}
	else:
		v.role = "GUNNER"
		v.klass = "REMOTE GUNNERY"
	if control == "fake":
		v.chip = "GEAR N"
		st.vweapon = {"name": "MAIN GUN", "ready_f": -1.0, "count": 18, "count_of": 40, "state": ""}
	st.vehicle = v
	var ip := String(g.interaction_prompt()) if g.has_method("interaction_prompt") else ""
	st.exit = nm(ip)
