## V70 W8 look sheets (refill 32 W8, Costa playtest n43 "some shadows a little dark; vibrancy pass option"). Fiction: a video game.
## Joins the sweep stills into one 2x2 sheet per camera spot: top-left A_now, top-right B_lighter_shadows, bottom-left C_more_vivid,
## bottom-right D_both, each 960x540 (sheet 1920x1080 JPG). A readout for a taste call, not a gauge; nothing is applied to the game.
## godot --headless --path . --script res://tests/v70w8look/sheet.gd -- --in=<abs dir of sweep pngs> --out=<abs dir>
extends SceneTree

const ORDER := ["A_now", "B_lighter_shadows", "C_more_vivid", "D_both"]

func _initialize() -> void:
	var src := ""
	var dst := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--in="): src = a.substr(5)
		if a.begins_with("--out="): dst = a.substr(6)
	DirAccess.make_dir_recursive_absolute(dst)
	var spots := {}
	for f in DirAccess.get_files_at(src):
		if f.begins_with(ORDER[0] + "__") and f.ends_with(".png"):
			spots[f.trim_prefix(ORDER[0] + "__").trim_suffix(".png")] = true
	var made := 0
	for spot in spots.keys():
		var sheet := Image.create(1920, 1080, false, Image.FORMAT_RGB8)
		var ok := true
		for i in ORDER.size():
			var im := Image.load_from_file(src.path_join("%s__%s.png" % [ORDER[i], spot]))
			if im == null:
				ok = false
				break
			im.convert(Image.FORMAT_RGB8)
			im.resize(960, 540, Image.INTERPOLATE_BILINEAR)
			sheet.blit_rect(im, Rect2i(0, 0, 960, 540), Vector2i((i % 2) * 960, (i >> 1) * 540))
		if ok:
			sheet.save_jpg(dst.path_join("W8_%s.jpg" % spot), 0.85)
			made += 1
	print("W8SHEET %d sheets from %d spots -> %s" % [made, spots.size(), dst])
	quit(0 if made > 0 else 1)
