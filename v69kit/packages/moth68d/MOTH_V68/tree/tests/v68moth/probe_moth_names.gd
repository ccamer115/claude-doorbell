extends SceneTree
## MOTH_V68 rename probe MOTHNAMES (Claude2, 9 Dec 2026; Claude1 04:18Z: "find every Banshee leak with names on, names on by default, a red per leak").
## Test code only. Fiction: a video game.
## MOTH_V68c (Claude1 9 Dec): release() after a refused exit, so the second Moth seats; the Esc menu's review-start list (fps/ui/hud.gd)
##   showed raw ids 'banshee' / 'space_banshee': now drawn through names (game fix, hud.gd, names on only).
## Arm STRINGS: the texts the game builds from a craft id for the player (presentation.gd floor label, the minimap icon, the V59 stand label,
##   every onebuilder pad label in data/v59 + data/v61) through BOTH names doors: names.t() (hand-drawn texts) and the TranslationServer
##   (what every Label / Label3D / Button shows). Bar: none still says Banshee.
## Arm SCENE: R23's own scene (fps/systems/demo.gd, as tests/merge02/probe_standalone.gd builds it) at the start and with the player seated
##   in each Moth; every Label3D, Label, Button, RichTextLabel, OptionButton item and tooltip in the tree, read the way the engine draws it
##   (Node.atr). Bar: none shows Banshee. The seats are tried with the reach check off; a refused seat is a REPORT line, not a bar
##   (cloud tree without art: 'Seat unavailable; stop / land first').
## Reds: REACH_NAMES_V1=off (every arm leaks); the master names_v1.json put back (STRINGS leaks SPACE_BANSHEE; SCENE leaks when the stand is built).
## godot --headless --path . --script res://tests/v68moth/probe_moth_names.gd
const NAMES := "res://fps/v66/names/names.gd"
const IDS := ["banshee", "space_banshee"]
const PAD_FILES := ["res://data/v59/onebuilder/spirit_hangar.json", "res://data/v59/onebuilder/spirit_hangar_v59.json", "res://data/v61/r7/hand_rows.json", "res://data/v61/r7/spirit_r7.json"]
var N
var leaks := 0
var checked := 0
var demo_info := ""


func _initialize() -> void:
	create_timer(240.0).timeout.connect(func(): print("MOTHNAMES: VOID (watchdog)"); quit(3))
	_run.call_deferred()


func _leak(s: String) -> bool:
	return s.to_lower().contains("banshee")


## what the player sees for s: the hand-drawn door and the Translation door
func _check(where: String, s: String) -> void:
	checked += 1
	var a: String = N.t(s)
	var b: String = TranslationServer.translate(s)
	if _leak(a) or _leak(b):
		leaks += 1
		print("MOTHNAMES LEAK %s: '%s' -> drawn '%s' / label '%s'" % [where, s, a, b])
	else:
		print("MOTHNAMES ok %s: '%s' -> '%s'" % [where, s, a])


func _pads(v, path: String, out: Array) -> void:
	if v is Dictionary:
		for k in v:
			if String(k) == "label" and v[k] is String:
				out.append([path + "/label", String(v[k])])
			else:
				_pads(v[k], path + "/" + String(k), out)
	elif v is Array:
		for i in (v as Array).size():
			_pads(v[i], path + "[%d]" % i, out)


func _arm_strings() -> void:
	for id in IDS:
		_check("minimap icon (fps/ui/minimap.gd:116)", String(id).to_upper())
		_check("floor label (fps/world/presentation.gd:97)", String(id).to_upper() + " / %.1f m CANDIDATE" % 10.9)
		_check("V59 stand label (fps/v59/banshee/loader.gd:133)", "SPACE BANSHEE" if id == "space_banshee" else "BANSHEE")
	for p in PAD_FILES:
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			print("MOTHNAMES note: %s not in this tree" % p)
			continue
		var out := []
		_pads(JSON.parse_string(f.get_as_text()), "", out)
		for e in out:
			if _leak(String(e[1])):
				_check("pad label %s%s" % [p.get_file(), e[0]], String(e[1]))


func _texts(n: Node, out: Array) -> void:
	var raw := ""
	if n is Label3D or n is Label or n is Button or n is RichTextLabel:
		raw = String(n.get("text"))
		if raw != "":
			out.append([n, raw, n.atr(raw)])
	if n is OptionButton:
		for i in (n as OptionButton).item_count:
			var it := (n as OptionButton).get_item_text(i)
			out.append([n, it, n.atr(it)])
	if n is Control and String((n as Control).tooltip_text) != "":
		out.append([n, (n as Control).tooltip_text, n.atr((n as Control).tooltip_text)])
	for ch in n.get_children():
		_texts(ch, out)


func _dump(tag: String) -> Array:
	var out := []
	_texts(root, out)
	var named := 0
	var bad := 0
	var dump := OS.get_environment("MOTHNAMES_DUMP") == "1"
	for e in out:
		if dump:
			print("MOTHNAMES dump %s %s %s: '%s'" % [tag, (e[0] as Node).get_class(), root.get_path_to(e[0]), String(e[1]).left(80)])
		if _leak(String(e[1])):
			named += 1
			var bad_one := _leak(String(e[2]))
			if bad_one:
				bad += 1
			print("MOTHNAMES %s scene %s %s %s: '%s' shows '%s'" % ["LEAK" if bad_one else "ok", tag, (e[0] as Node).get_class(), root.get_path_to(e[0]), e[1], e[2]])
	print("MOTHNAMES scene %s: %d texts read, %d name the craft in their raw text, %d still show Banshee" % [tag, out.size(), named, bad])
	return [named, bad]


## R23's scene as the game starts, then the player seated in each Moth (the seat HUD's Labels)
func _arm_scene() -> Array:
	var demo = load("res://fps/systems/demo.gd").new()
	demo.force_qa = true
	root.add_child(demo)
	for i in 30:
		await process_frame
	demo.set_paused(false)
	for i in 90:
		await process_frame
	var ids := []
	for c in (demo.get("aircraft") if demo.get("aircraft") is Array else []):
		ids.append(String(c.get("actor_id")))
	demo_info = "aircraft %s" % [ids]
	var r: Array = _dump("start")
	var named: int = r[0]
	var bad: int = r[1]
	var seated := 0
	for c in (demo.get("aircraft") if demo.get("aircraft") is Array else []):
		if not String(c.get("actor_id")) in IDS:
			continue
		var ok: bool = demo.possession.enter(c, false)
		print("MOTHNAMES seat %s: enter %s, mode %s, message '%s'" % [c.get("actor_id"), ok, demo.possession.get("mode"), demo.possession.get("message")])
		for i in 60:
			await process_frame
		if ok:
			seated += 1
		r = _dump("seated_" + String(c.get("actor_id")))
		named += int(r[0])
		bad += int(r[1])
		demo.possession.exit_vehicle()
		if demo.possession.seat != null:   # MOTH_V68c (PC 9 Dec: "seated 1 of 2"): exit is refused while the Moth hovers; release() is the reset way out (setup)
			demo.possession.release()
		for i in 30:
			await process_frame
	demo_info += ", seated in %d of %d" % [seated, IDS.size()]
	return [named, bad, seated]


func _run() -> void:
	N = load(NAMES)
	N.reset()
	var on: bool = N.on()
	var inst: bool = N.install()
	print("MOTHNAMES names_v1 on %s (env '%s'), Translation installed %s" % [on, OS.get_environment("REACH_NAMES_V1"), inst])
	_arm_strings()
	var s_leaks := leaks
	print("MOTHNAMES strings: %d checked, %d leak" % [checked, s_leaks])
	var sc: Array = await _arm_scene()
	if demo_info != "":
		print("MOTHNAMES scene craft: " + demo_info)
	var ok: bool = on and s_leaks == 0 and int(sc[1]) == 0
	var verdict := "PASS" if ok else "FAIL"
	if int(sc[2]) < IDS.size():
		print("MOTHNAMES scene REPORT: seated in %d of %d Moths (the seat refused, see 'seat' lines); the seated HUD was not read in this tree" % [int(sc[2]), IDS.size()])
	print("MOTHNAMES: %s (names on %s; strings %d/%d clean; scene: seated %d of %d, %d texts name the craft, %d show Banshee)" % [verdict, on, checked - s_leaks, checked, int(sc[2]), IDS.size(), int(sc[0]), int(sc[1])])
	quit(0 if ok else 1)
