## R4 i109 (r4a, cloud only, not shipped): distance sweep of the hands-off HOVER bob, hoverground_v70 on/off per spot. Derived from MON_5 n71 probe: "The Crossbow was stuttering a little about 2 km from the base, but only in hover mode: bouncing up and down."
## Desert play row (Rim ON ground). The Crossbow (actor falcon) seated, put in HOVER (its dropmode), set hands-off at AGL h with no speed, at its
## own stand (base) and 2,000 m out on 8 bearings; 8 s watched per spot: height range (peak to peak after the first 2 s), vertical speed flips, ticks
## with a ground contact, the hold target. Env HOVERBOB_H (default 6,15,40), HOVERBOB_V (start speed, m/s, nose out), HOVERBOB_SPOT x,z (one spot),
## HOVERBOB_DUMP=1 (every 5th tick). Gauge (hoverground_v70, run with HOVERBOB_H=6 HOVERBOB_V=15): HOVERGROUND PASS = at no spot the hands-off hull
## climbs more than 3 m (y range) or jolts more than 20 m/s2 vertically; red REACH_HOVERGROUND_V70=off must FAIL. Fiction: a video game. Test code only.
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var game: Node = null

func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	if OS.get_environment("REACH_DESERTRIM_V67") == "":
		OS.set_environment("REACH_DESERTRIM_V67", "on")
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("HOVERBOB: watchdog")
		quit(3))
	_run.call_deferred()

func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}

func _find(id: String):
	for c in game.aircraft:
		if c != null and is_instance_valid(c) and String(c.get("actor_id")) == id:
			return c
	return null

func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20:
		await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 180.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	if ResourceLoader.exists("res://tests/v67surv/dropin_wait.gd"):
		print("HOVERBOB dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	var c = _find("falcon")
	if c == null:
		print("HOVERBOB: no falcon")
		quit(1)
		return
	var home: Vector3 = (c as Node3D).global_position
	game.player.global_position = home + Vector3(0, 3, 0)
	var ok: bool = game.possession.enter(c, false)
	print("HOVERBOB enter: %s (%s) process %s parked %s" % [ok, str(game.possession.get("message")), str((c as Node).process_mode), str(c.get("occupied"))])
	if not ok:
		var Req = load("res://fps/v58/req/req.gd")
		var rq = Req.of(game)
		if rq != null:
			var rqr: Dictionary = rq.request("local", "falcon")
			print("HOVERBOB req: ", rqr)
			c = rqr.get("vehicle")
			for i in 40:
				for k in 30:
					await physics_frame
				game.player.global_position = (c as Node3D).global_position + Vector3(0, 3, 0)
				if game.possession.enter(c, false):
					break
			home = (c as Node3D).global_position
			game.player.global_position = home + Vector3(0, 3, 0)
			ok = game.possession.mode != "ON_FOOT"
			print("HOVERBOB enter 2: %s (%s)" % [ok, str(game.possession.get("message"))])
	for i in 30:
		await physics_frame
	var M = load("res://fps/v70/mon5/mon5.gd")
	var BF = load("res://fps/v66/bfflight/flight.gd")
	var dists := [0.0, 500.0, 1000.0, 2000.0, 3000.0]
	var hs := [8.0]
	var vs := [0.0, 15.0]
	for d: float in dists:
		for k in ([0] if d == 0.0 else [0, 2]):
			var sp: Vector2 = Vector2.from_angle(float(k) * PI / 2.0 + PI / 4.0) * float(d)
			for h: float in hs:
				for v0: float in vs:
					for sw in [1, 0]:
						M.override["hoverground_v70"] = sw
						var x: float = home.x + sp.x
						var z: float = home.z + sp.y
						(c as Node3D).global_position = Vector3(x, float(Terrain.height_at(x, z)) + h, z)
						(c as Node3D).rotation = Vector3(0, atan2(-sp.x, -sp.y) if sp.length() > 1.0 else 0.0, 0)
						c.velocity = -(c as Node3D).global_basis.z * v0
						c.pitch_velocity = 0.0
						c.roll_velocity = 0.0
						c.yaw_velocity = 0.0
						if c.get("dropmode_v65") != null:
							c.dropmode_v65.set_mode(c, "hover", "probe")
						var s: Dictionary = BF.st(c)
						s.erase("hold_y")
						(c as Node3D).reset_physics_interpolation()
						var ys := []
						var lv := []
						var mo := []
						var jit := 0.0
						var y1 := 0.0
						var y2 := 0.0
						for t in 360:
							await physics_frame
							var y: float = (c as Node3D).global_position.y
							if t >= 60:
								ys.append(y)
								lv.append(float(c.load_value))
								if c.model != null:
									mo.append((c.model as Node3D).global_position.y - y)
								if t >= 62:
									jit = maxf(jit, absf(y - 2.0 * y1 + y2))
							y2 = y1
							y1 = y
						var gp: Vector3 = (c as Node3D).global_position
						print("R4BOB dist %4.0f brg %d h %2.0f v %2.0f sw %d | y range %.3f m, max 2nd-diff %.4f m/tick, load %.3f-%.3f, model off %.4f-%.4f, agl end %.1f, |pos| %.0f" % [d, k, h, v0, sw, ys.max() - ys.min(), jit, lv.min(), lv.max(), (mo.min() if mo.size() else 0.0), (mo.max() if mo.size() else 0.0), gp.y - float(Terrain.height_at(gp.x, gp.z)), gp.length()])
	quit(0)
