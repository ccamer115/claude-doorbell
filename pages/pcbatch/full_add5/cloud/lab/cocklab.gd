extends "res://tests/v68/edgecaps/probe_e2_68.gd"
## ADD5 lab (cloud only): walks from cockpit starts at given headings; prints every stop and the dead count.
## args: yaw=<deg> tilt=<px>,<rz> starts=x,y,z;x,y,z hd=a:b:step crouch=1|0|2 (2 = both) full=1 (dead8 instead of fast) n=<ticks>
var A := {}

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if "=" in s:
			A[s.get_slice("=", 0)] = s.substr(s.find("=") + 1)
	for kv in [["REACH_CRAFTW1_V66", "on"], ["REACH_CRAFTW1_ROSTER_V66", "on"], ["REACH_CRAFTW1_WALK_V66", "on"], ["REACH_VULFIX_V66", "off"], ["REACH_VULENGINES_V66", "off"]]:
		if OS.get_environment(kv[0]) == "":
			OS.set_environment(kv[0], kv[1])
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	if A.has("yaw") or A.has("tilt"):
		game.craft_yaw_deg = float(A.get("yaw", "0"))
		game.craft_at = Vector3(40.0, 3.0, -20.0)
	if A.has("at"):
		var c := String(A["at"]).split(",")
		game.craft_at = Vector3(float(c[0]), float(c[1]), float(c[2]))
	if A.has("tilt"):
		var t := String(A["tilt"]).split(",")
		game.craft_tilt_deg = Vector3(float(t[0]), 0.0, float(t[1]))
	root.add_child(game)
	_run.call_deferred()


func _run() -> void:
	await _f(10)
	for n in root.find_children("CraftW1", "", true, false):
		if n.get("craft") != null and String(n.craft.actor_id) == "vulture":
			ab = n
	craft = ab.craft
	pl = game.player
	game.qa_mode = true
	var starts := []
	for st in String(A.get("starts", "0,5.2,-12.6")).split(";"):
		var c := st.split(",")
		starts.append(Vector3(float(c[0]), float(c[1]), float(c[2])))
	var h := String(A.get("hd", "120:120:7.5")).split(":")
	var hds := []
	var hh := float(h[0])
	while hh <= float(h[1]) + 0.001:
		hds.append(hh)
		hh += float(h[2])
	var cr := int(A.get("crouch", "1"))
	var crs := [true] if cr == 1 else ([false] if cr == 0 else [false, true])
	var nt := int(A.get("n", "90"))
	var locks := 0
	var walks := 0
	var n0: int = U.nudges
	print("COCK CRAFT at %s yaw %s tilt %s, edgecaps %s" % [str(craft.global_position), A.get("yaw", "0"), A.get("tilt", "0,0"), str(EC.on())])
	for crouch in crs:
		for st in starts:
			var fw := _floor_w(st)
			if not _clear(fw, crouch):
				print("COCK start %s %s not clear" % [str(st), "crouched" if crouch else "standing"])
				continue
			for hd in hds:
				await _put(fw, crouch)
				var an := deg_to_rad(float(hd))
				var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), nt, crouch)
				var d := 0
				if A.get("full", "0") == "1": d = await _dead8(e, crouch)
				else: d = await _dead8_fast(e, crouch)
				walks += 1
				var le := _l(e)
				if d >= 6: locks += 1
				if d >= 6 or A.get("v", "0") == "1":
					print("COCK %s %s %.2f deg %s -> stop %s, %d of 8 dead%s" % ["LOCK" if d >= 6 else "walk", str(st), float(hd), "crouched" if crouch else "standing", str(le.snapped(Vector3.ONE * 0.001)), d, "" if d < 6 else " zone " + _zone(le)])
	print("COCK DONE walks %d locks %d set-downs %d" % [walks, locks, U.nudges - n0])
	quit(0)
