## RIDGEFIX v1.4.2 SPLATCHK: the imported splat0 (what the game reads) must keep the packed gravel the png on disk has on every road point.
## godot --headless --script res://tests/v68ridgefix/splat_check.gd -- --dir=res://data/v67/desertrim/ [--map=<desert_map.json dir>]
## SPLATCHK: PASS when no road point reads packed >= 0.9 on disk but < 0.5 imported. Fiction: a video game.
extends SceneTree

func _initialize() -> void:
	var dir := "res://data/v67/desertrim/"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--dir="): dir = String(a).substr(6)
	var tex = load(dir + "splat0_4m.png")
	var imp: Image = (tex as Texture2D).get_image()
	if imp.is_compressed(): imp.decompress()
	var raw := Image.load_from_file(ProjectSettings.globalize_path(dir + "splat0_4m.png"))
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "desert_map.json"))
	var rim: Dictionary = m["features"]["rim"]
	var lines: Array = []
	for p in rim["plateaus"]: lines.append(["ramp_" + String(p["id"]), p["ramp_path"]])
	for b in rim.get("buttes", []): lines.append(["butte_%d" % int(b["i"]), b["road_path"]])
	for r in (rim.get("ridgefix_v68", {}) as Dictionary).get("roads", []): lines.append([String(r["id"]), r["road_path"]])
	var n := 0
	var lost := 0
	var worst := ""
	for L in lines:
		var ln := 0
		var ll := 0
		for q in L[1]:
			var px := clampi(int(round((float(q[0]) + 6000.0) / 4.0)), 0, raw.get_width() - 1)
			var pz := clampi(int(round((float(q[1]) + 6000.0) / 4.0)), 0, raw.get_height() - 1)
			var g0 := raw.get_pixel(px, pz).g
			if g0 < 0.9: continue
			ln += 1
			if imp.get_pixel(px, pz).g < 0.5: ll += 1
		n += ln; lost += ll
		if ll > 0: worst += " %s %d/%d" % [L[0], ll, ln]
	print("SPLATCHK: %s (%s: %d of %d gravel road points lost in the import)%s" % ["PASS" if lost == 0 else "FAIL", dir, lost, n, worst])
	quit(0 if lost == 0 else 1)
